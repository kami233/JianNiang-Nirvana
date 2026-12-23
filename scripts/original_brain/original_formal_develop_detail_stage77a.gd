extends Control
signal close_requested
signal o8c_request_intent(intent: Dictionary)
const Develop=preload("res://scripts/original_brain/original_formal_develop_preview_stage77.gd")
const DevelopResult=preload("res://scripts/original_brain/original_develop_result_stage84.gd")
const DevelopItemDesc=preload("res://scripts/original_brain/original_develop_itemdesc_stage77b.gd")
const BODY="res://legacy_res/UIFont/fzzy.ttf"
const TITLE="res://legacy_res/UIFont/a11g2/30haohan.fnt"
const LEVEL="res://legacy_res/UIFont/a11g2/20fangzheng.fnt"
var missing: Array[String]=[]
var body_font: Font
var title_font: Font
var level_font: Font
var _gray: ShaderMaterial
var port: RefCounted=Develop.new()
var contract: Dictionary={}
var _result_config: Dictionary={}
var fb: Dictionary={}
var owned: Dictionary={}
var selected: Dictionary={}
var locked: Array=[]
var money: int=-1
var gold: int=-1
var player_level: int=-1
var projection: Dictionary={}
var last_intent: String=""
var _labels: Dictionary={}
var _locks: Array[TextureButton]=[]
var _nums: Array[Label]=[]
var _seconds: Array[Label]=[]
var _subs: Array[TextureButton]=[]
var _bar_current: TextureProgressBar
var _bar_preview: TextureProgressBar
var _max: TextureRect
var _reset: TextureButton
var _reset_block: TextureButton
var _progress_tween: Tween
var _num_centers: Array[float]=[50.0,50.0,50.0]
var _material_modal: Control
var _reset_modal: Control
var _reset_quote: Dictionary={}
var _reset_preview: Dictionary={}
var _result_modal: Control
var _result_pending: bool=false
var _result_generation: int=0
func _font(path: String) -> Font:
    var f: Font=load(path) as Font if ResourceLoader.exists(path) else null
    if f==null and not missing.has(path): missing.append(path)
    return f
func _tex(rel: String) -> Texture2D:
    var path: String="res://legacy_res/"+rel
    var t: Texture2D=load(path) as Texture2D if ResourceLoader.exists(path) else null
    if t==null and not missing.has(rel): missing.append(rel)
    return t
func _node(p: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    var n:=Control.new()
    n.name=id; n.position=xy; n.size=wh; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    p.add_child(n)
    return n
func _sprite(p: Control,id: String,rel: String,at: Vector2,anchor: Vector2=Vector2(0.5,0.5),factor: float=1.0) -> TextureRect:
    var n:=TextureRect.new()
    n.name=id; n.texture=_tex(rel); n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; n.stretch_mode=TextureRect.STRETCH_SCALE; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null: n.size=n.texture.get_size()*factor
    n.position=at-n.size*anchor
    p.add_child(n)
    return n
func _label(p: Control,id: String,txt: String,at: Vector2,fs: int,col: String,anchor: Vector2=Vector2(0.5,0.5),font: Font=null) -> Label:
    var n:=Label.new()
    n.name=id; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    n.add_theme_font_override("font",font if font!=null else body_font)
    n.add_theme_font_size_override("font_size",fs); n.add_theme_color_override("font_color",Color(col))
    n.text=txt
    p.add_child(n)
    n.size=n.get_combined_minimum_size()
    n.position=at-n.size*anchor
    return n
func _button(p: Control,id: String,rel: String,at: Vector2,wh: Vector2,action: Callable) -> TextureButton:
    var n:=TextureButton.new()
    n.name=id; n.texture_normal=_tex(rel); n.ignore_texture_size=true; n.stretch_mode=TextureButton.STRETCH_SCALE; n.size=wh; n.position=at-wh*0.5
    n.pressed.connect(action); p.add_child(n)
    return n
func _color(c: String) -> String:
    # Reuse the accepted list adapter's provisional native palette.
    return str({"green":"7DDE65","white":"FFFFFF","blue":"58B7FF","purple":"D57EFF","orange":"FE8A01"}.get(c,"FFFFFF"))
func _portrait(p: Control,id: String,at: Vector2,cfg: Dictionary,fac: float,gray: bool,selected: bool,level: int) -> Control:
    var n: Control=_node(p,id,at-Vector2(55,55)*fac,Vector2(110,110))
    n.scale=Vector2.ONE*fac
    var color: String=str(cfg["color"])
    _sprite(n,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    var ground: TextureRect=_sprite(n,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    var head: TextureRect=_sprite(n,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    var select: TextureRect=_sprite(n,"idSelect","UIPlay/110x110cover.png",Vector2(55,55)); select.visible=selected
    var border: TextureRect=_sprite(n,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
    _sprite(n,"idType","UIIcon/EquipType/elem-"+str(cfg["element_type"])+".png",Vector2(107,3),Vector2(1,0))
    _label(n,"idLevel",str(level) if level>0 else "",Vector2(18,96),20,"FFFFFF",Vector2(0.5,0.5),level_font)
    var gz: int=int(str(int(cfg["id"])).substr(6,1))
    var g: Label=_label(n,"idGaiZaoLevel","+"+str(gz),Vector2(105,96),20,"FFFFFF",Vector2(1,0.5),level_font); g.visible=gz>0
    if gray:
        # shaderGray is represented by a luminance shader; exact Cocos coefficients not certified.
        ground.material=_gray; head.material=_gray; border.material=_gray
    return n
func _prop(p: Control,id: String,kind: String,title: String,value: String,at: Vector2) -> void:
    var n: Control=_node(p,id,at,Vector2.ZERO)
    _sprite(n,"idType","UIPlay/prop-"+kind+".png",Vector2(-10,0))
    _label(n,"idTypeMsg",title,Vector2(15,0),25,"FFEABD",Vector2(0,0.5))
    _label(n,"idOldValue",value,Vector2(80,0),25,"FFFBF0",Vector2(0,0.5))
func _panel(p: Control,id: String,xy: Vector2,wh: Vector2,rel: String) -> Control:
    var n: Control=_node(p,id,xy,wh)
    var bg:=NinePatchRect.new(); bg.texture=_tex(rel); bg.size=wh; bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: bg.set_patch_margin(side,8)
    n.add_child(bg); return n
func _action(p: Control,id: String,text_value: String,at: Vector2,action: Callable,small: bool=false) -> TextureButton:
    var b: TextureButton=_button(p,id,"UIPlay/btn-1-nor.png",at,Vector2(174,68),action)
    b.texture_pressed=_tex("UIPlay/btn-1-sel.png"); b.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    _label(b,"idText",text_value,Vector2(87,34),25 if small else 30,"FFFFFF",Vector2(0.5,0.5),_font("res://legacy_res/UIFont/25haohan.fnt") if small else title_font)
    return b
func _progress(p: Control,id: String,center: Vector2) -> TextureProgressBar:
    var b:=TextureProgressBar.new(); b.name=id; b.texture_progress=_tex("UIPlay/exp-progress.png"); b.max_value=100; b.step=0.0; b.fill_mode=TextureProgressBar.FILL_LEFT_TO_RIGHT; b.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if b.texture_progress!=null: b.size=b.texture_progress.get_size()
    b.position=center-b.size*0.5; p.add_child(b); return b
func _set_text(n: Label,t: String,at: Vector2,anchor: Vector2=Vector2(0,0.5)) -> void:
    n.text=t; n.size=n.get_combined_minimum_size(); n.position=at-n.size*anchor
func _material(p: Control,i: int) -> void:
    var key: String=str(7011+i)
    var m: Dictionary=contract["materials"][key]
    var n: Control=_node(p,"idItem"+str(i+1),Vector2(124+160*i,105)-Vector2(55,55),Vector2(110,110))
    n.set_meta("item_id",int(key))
    _button(n,"idMaterialTap","UIPlay/110x110card.png",Vector2(55,55),Vector2(110,110),func(): _add(key))
    _sprite(n,"idGround","UIPlay/bj-"+str(m["color"])+".png",Vector2(55,55))
    _sprite(n,"idHeadImage","Items/MiniItems/"+str(m["c_icon"])+".png",Vector2(55,55))
    _sprite(n,"idColor","UIIcon/iconKuang/prop-"+str(m["color"])+".png",Vector2(55,55))
    _nums.append(_label(n,"idNum","",Vector2(50,125),24,"FFFFFF"))
    _seconds.append(_label(n,"idSecondNum","",Vector2(50,125),24,"FFFFFF"))
    _subs.append(_button(n,"idSub","UIPlay/FabaoEnchant/item-sub.png",Vector2(100,10),Vector2(40,40),func(): _sub(key)))
func _update() -> bool:
    projection=port.call("project",fb,selected,owned,money,gold,locked)
    if not projection.get("ok",false): return false
    var next: Dictionary=projection["preview"]
    _set_text(_labels["level"],"开发"+str(next["level"])+"级",Vector2(20,30))
    _set_text(_labels["exp"],str(next["exp"])+"/"+str(next["required"]),Vector2(200,30),Vector2(0.5,0.5))
    _labels["exp"].visible=not next["max_visible"]; _max.visible=next["max_visible"]
    _bar_current.value=100.0*float(projection["exp"])/float(port.call("required_exp",int(projection["level"])))
    # UIFabaoEnchant.UpdateProps: CCProgressFromTo(0.1, old < new ? old : 0, new).
    var target_percent: float=100.0*float(next["exp"])/float(next["required"])
    var old_percent: float=_bar_preview.value
    if _progress_tween!=null and _progress_tween.is_valid(): _progress_tween.kill()
    _bar_preview.value=old_percent if old_percent<target_percent else 0.0
    _progress_tween=create_tween()
    _progress_tween.tween_property(_bar_preview,"value",target_percent,0.1).set_trans(Tween.TRANS_LINEAR)
    _bar_current.visible=int(projection["resource_cost"])==0; _bar_preview.visible=not _bar_current.visible
    for i in range(3):
        var prop: Dictionary=projection["props"][i]
        var label: Label=_labels["prop"+str(i)]
        _set_text(label,str(prop["text"]),Vector2(110,31+52*i))
        label.add_theme_color_override("font_color",Color(str({"white":"BDFFF1","green":"66FE6A","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A","gray":"C8C7C5"}.get(prop["color"],"BDFFF1"))))
        var disabled: bool=int(projection["level"])==0 or (locked.size()==2 and not locked.has(i))
        var icon: String="small-dislock" if disabled else ("small-lock" if locked.has(i) else "small-unlock")
        var t: Texture2D=_tex("UIIcon/Enchant/"+icon+".png")
        _locks[i].texture_normal=t; _locks[i].texture_disabled=t; _locks[i].disabled=disabled
        var key: String=str(7011+i); var count: int=int(selected.get(key,0))
        var have: String=str(int(owned[key])) if owned.has(key) else "?"
        # FabaoEnchant/UIMaterialItemBase.SetTwoNum overrides its parent.
        # Inherited SetNum clears second label but does not reset the x anchor.
        if count>0: _num_centers[i]=55.0
        _set_text(_nums[i],str(count)+"/"+have if count>0 else have,Vector2(_num_centers[i],125),Vector2(0.5,0.5))
        _set_text(_seconds[i],"",Vector2(50,125))
        _subs[i].visible=count>0
    _set_text(_labels["money"],str(projection["resource_cost"]),Vector2(350,215))
    _labels["money"].add_theme_color_override("font_color",Color("FF0000" if projection["money_enough"]==false else "FFFFFF"))
    _set_text(_labels["gold"],str(projection["adjust_gold_cost"]),Vector2(465,41))
    _labels["gold"].add_theme_color_override("font_color",Color("FF0000" if projection["gold_enough"]==false else "FFFFFF"))
    _reset.disabled=int(projection["level"])==0; _reset_block.visible=_reset.disabled
    return missing.is_empty()
func _modal_open() -> bool:
    return (is_instance_valid(_reset_modal) and not _reset_modal.is_queued_for_deletion()) or _result_pending or (is_instance_valid(_result_modal) and not _result_modal.is_queued_for_deletion()) or (is_instance_valid(_material_modal) and not _material_modal.is_queued_for_deletion())
func _open_material_info(key: String) -> void:
    if _modal_open(): last_intent="ITEMDESC_ALREADY_OPEN"; return
    var popup: Control=DevelopItemDesc.new()
    add_child(popup)
    if not bool(popup.call("configure_develop_item",self,int(key))):
        print("A11K2_ITEMDESC_RESOURCE_BLOCKED "+JSON.stringify(popup.get("resources_missing")))
        remove_child(popup); popup.queue_free(); last_intent="ITEMDESC_RESOURCE_BLOCKED"; return
    _material_modal=popup
    popup.tree_exited.connect(func(): _material_modal=null)
    last_intent="ITEMDESC_SOURCE_READONLY"
func _add(key: String) -> void:
    if _modal_open(): last_intent="ITEMDESC_ALREADY_OPEN"; return
    if int(projection["preview"]["level"])>=6: last_intent="MAX_LEVEL"; return
    if not owned.has(key): last_intent="INVENTORY_UNQUALIFIED"; return
    if int(owned[key])<=0: _open_material_info(key); return
    if int(selected.get(key,0))<int(owned[key]): selected[key]=int(selected.get(key,0))+1
    _update()
func _sub(key: String) -> void:
    if _modal_open(): return
    if int(selected.get(key,0))>0: selected[key]=int(selected[key])-1
    _update()
func _auto() -> void:
    if _modal_open(): return
    # Original ResetSpendItems precedes current-level ceiling check.
    if int(fb["m_enchant_level"])>=6:
        selected.clear(); _update(); last_intent="MAX_LEVEL"; return
    if owned.size()!=4: last_intent="INVENTORY_UNQUALIFIED"; return
    selected=port.call("auto_select",int(fb["m_enchant_level"]),int(fb["m_enchant_exp"]),owned); _update()
func _lock(i: int) -> void:
    if _modal_open(): return
    if int(fb["m_enchant_level"])==0: return
    _reset_preview={}
    if locked.has(i): locked.erase(i)
    elif locked.size()<2: locked.append(i)
    _update()
# Original ResetFabaoProps: m_cost is local metadata, not a wire field.
func _reset_plan() -> Dictionary:
    if player_level<0: return {"reason":"PLAYER_LEVEL_UNQUALIFIED"}
    if player_level<23: return {"reason":"RESET_LEVEL_23"}
    if int(fb.get("m_enchant_level",0))==0: return {"reason":"NOT_DEVELOPED"}
    if gold<0: return {"reason":"GOLD_UNQUALIFIED"}
    var q: Dictionary=port.call("project",fb,selected,owned,money,gold,locked)
    if not q.get("ok",false): return {"reason":"RESET_PROJECTION_INVALID"}
    if not q["gold_enough"]: return {"reason":"GOLD_INSUFFICIENT"}
    var raw_host: Variant=fb.get("m_host",null)
    if not (typeof(raw_host)==TYPE_INT or typeof(raw_host)==TYPE_FLOAT): return {"reason":"RESET_HOST_UNQUALIFIED"}
    var host: int=int(raw_host)
    if float(raw_host)!=float(host) or host < -1: return {"reason":"RESET_HOST_UNQUALIFIED"}
    var indices: Array=[]
    var affected: Array=[]
    for i in range(3):
        if locked.has(i): indices.append(i)
        else: affected.append(i+1)
    var packet: Dictionary={"m_from_card":host>0,"m_card_inst_id":host if host>0 else 0,"m_fabao_inst_id":int(fb["m_fabao_inst_id"]),"m_lock_prop_idx1":indices[0] if indices.size()>0 else -1,"m_lock_prop_idx2":indices[1] if indices.size()>1 else -1}
    return {"ok":true,"code":1451,"dest":122,"response_ok":9003531,"packet":packet,"quoted_gold":int(q["adjust_gold_cost"]),"orange_confirmation":q["orange_confirmation"],"effect_rows":affected,"effect_path":"Res/Animation/xilian.plist","effect_prefix":"Xilian_","effect_frames":12,"effect_duration":0.6,"sent":false,"gameplay_authorized":false,"master_blocked":14}
func _reset_witness(plan: Dictionary) -> Dictionary:
    return {"plan":plan.duplicate(true),"fb":fb.duplicate(true),"gold":gold,"player_level":player_level,"locked":locked.duplicate()}
func _reset_nine(p: Control,id: String,rel: String,wh: Vector2) -> void:
    var n:=NinePatchRect.new(); n.name=id; n.texture=_tex(rel); n.size=wh; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null:
        var sz: Vector2=n.texture.get_size()
        n.patch_margin_left=int(sz.x/3.0); n.patch_margin_right=n.patch_margin_left
        n.patch_margin_top=int(sz.y/3.0); n.patch_margin_bottom=n.patch_margin_top
    p.add_child(n)
func _reset_caption(p: Control,id: String,txt: String,wh: Vector2,font: Font,fs: int) -> Label:
    var n:=Label.new(); n.name=id; n.text=txt; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    n.add_theme_font_override("font",font); n.add_theme_font_size_override("font_size",fs); n.add_theme_color_override("font_color",Color.WHITE)
    n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    p.add_child(n); n.position=Vector2.ZERO; n.size=wh
    return n
func _reset_show(plan: Dictionary) -> void:
    var modal: Control=_node(self,"DevelopResetConfirm_A11O4A",Vector2.ZERO,size)
    modal.mouse_filter=Control.MOUSE_FILTER_STOP; modal.z_index=500; _reset_modal=modal
    _reset_quote=_reset_witness(plan)
    _reset_nine(modal,"idScreenCover","UIPlay/screencover.png",size)
    var layer: Control=_node(modal,"idLayer",(size-Vector2(537,400))*0.5,Vector2(537,400))
    _reset_nine(layer,"idFrame","UIPlay/kb-scale.png",layer.size)
    var title: TextureRect=_sprite(layer,"idBottomBack","UIPlay/biaotidikuang.png",Vector2(268.5,16),Vector2(0.5,1))
    _reset_caption(title,"idTitleLab","提 示",title.size,title_font,30)
    _sprite(layer,"idActionDecor","UIPlay/kb-scale_zs.png",Vector2(268.5,393),Vector2(0.5,1))
    # 15 glyphs at 25px: source short LabelTTF branch (<450px).
    var content: Label=_reset_caption(layer,"idContent","你有橙色属性未锁定，是否调整？",Vector2(450,70),body_font,25)
    content.position=Vector2(51.5,135)
    var ok: TextureButton=_button(layer,"idOk","UIPlay/btn-1-nor.png",Vector2(268.5,366),Vector2(174,68),Callable(self,"_reset_finish").bind(true))
    ok.texture_pressed=_tex("UIPlay/btn-1-sel.png"); ok.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    _reset_caption(ok,"idText","确 定",ok.size,title_font,30)
    _button(layer,"idCloseBtn","UIPlay/btn-closedlg.png",Vector2(488.5,10),Vector2(75,77),Callable(self,"_reset_finish").bind(false))
    if not missing.is_empty():
        _reset_finish(false); last_intent="RESET_CONFIRM_RESOURCE_BLOCKED"; return
    last_intent="ORANGE_CONFIRMATION_OPEN"
func _reset_finish(accept: bool) -> void:
    if not is_instance_valid(_reset_modal): return
    var plan: Dictionary=_reset_plan()
    var valid: bool=plan.get("ok",false) and plan.get("orange_confirmation",false) and _reset_witness(plan)==_reset_quote
    var modal: Control=_reset_modal; _reset_modal=null; _reset_quote={}
    modal.hide(); remove_child(modal); modal.queue_free()
    _reset_preview=plan if accept and valid else {}
    last_intent="RESET_TRANSACTION_BLOCKED" if accept and valid else ("RESET_CONFIRM_CANCELLED" if not accept else "RESET_CONFIRM_STALE")
    if accept and valid: _o8c_emit_reset(plan)
func _adjust() -> void:
    if _modal_open(): return
    _reset_preview={}
    var plan: Dictionary=_reset_plan()
    if not plan.get("ok",false): last_intent=str(plan["reason"]); return
    if plan["orange_confirmation"]: _reset_show(plan)
    else:
        _reset_preview=plan; last_intent="RESET_TRANSACTION_BLOCKED"
        _o8c_emit_reset(plan)
func _enchant() -> void:
    if _modal_open(): return
    if int(fb["m_enchant_level"])>=6: last_intent="MAX_LEVEL"
    elif money<0: last_intent="MONEY_UNQUALIFIED"
    elif projection["money_enough"]==false: last_intent="MONEY_INSUFFICIENT"
    elif int(projection["resource_cost"])==0: last_intent="SELECT_MATERIAL"
    else:
        last_intent="ENCHANT_TRANSACTION_BLOCKED"
        if player_level>=16 and projection.get("ok",false) and projection.get("money_enough")==true:
            var raw_host: Variant=fb.get("m_host",null)
            if not (typeof(raw_host)==TYPE_INT or typeof(raw_host)==TYPE_FLOAT): return
            var host: int=int(raw_host)
            if float(raw_host)!=float(host) or host < -1: return
            var materials: Array=[]
            for item in range(7011,7015):
                materials.append({"m_item_id":item,"m_quantity":int(selected.get(str(item),0))})
            var packet: Dictionary={"m_from_card":host>0,"m_card_inst_id":host if host>0 else 0,"m_fabao_inst_id":int(fb["m_fabao_inst_id"]),"m_materials":materials}
            o8c_request_intent.emit({"code":1450,"dest":122,"packet":packet,"gameplay_authorized":false,"sent":false})
func _o8c_emit_reset(plan: Dictionary) -> void:
    if plan.get("ok",false) and not plan.get("sent",true) and not plan.get("gameplay_authorized",true):
        o8c_request_intent.emit({"code":1451,"dest":122,"packet":plan["packet"].duplicate(true),"gameplay_authorized":false,"sent":false})
func configure(row: Dictionary,counts: Dictionary,fixture_money: int,fixture_gold: int,fixture_level: int) -> bool:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A11K1_DEVELOP_DETAIL_SOURCE.json"))
    if not raw is Dictionary or not port.call("load_source"): return false
    contract=raw; fb=row["fabao"].duplicate(true); owned=counts.duplicate(true); money=fixture_money; gold=fixture_gold; player_level=fixture_level
    var initial: Dictionary=port.call("project",fb,{},owned,money,gold,[])
    if not initial.get("ok",false): return false
    body_font=_font(BODY); title_font=_font(TITLE); level_font=_font(LEVEL)
    if not missing.is_empty(): return false
    name="NativePage_FabaoEnchant_A11K1"; size=Vector2(640,1138); mouse_filter=Control.MOUSE_FILTER_STOP
    _sprite(self,"idFullBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2(0,1138),Vector2(0,1))
    _sprite(self,"idFullWinTitleBack","UIPlay/fenjie/fenjieding.png",Vector2(320,0),Vector2(0.5,0))
    _label(self,"idFullWinTitle","装 备",Vector2(329,35),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    _button(self,"idWinClose","UIPlay/btn-back.png",Vector2(57,40),Vector2(65,72),func():
        if not _modal_open(): close_requested.emit())
    var outer: Control=_node(self,"UIFabaoEnchantBody",Vector2(0,1138-83-688),Vector2(640,688))
    _sprite(outer,"idHanger","UIPlay/FormMain/FormMain_diao.png",Vector2(320,-30),Vector2(0.5,1))
    _sprite(outer,"idDecoration","UIDec/zs_diaojia.png",Vector2(320,0),Vector2(0.5,1))
    _sprite(outer,"idTitleSprite","UIPlay/beijing-title.png",Vector2(320,-33),Vector2(0.5,1))
    _label(outer,"idMainTitle","开    发",Vector2(320,-58),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    var top: Control=_panel(outer,"idSummary",Vector2(30,0),Vector2(580,211),"UIPlay/di2.png")
    var cfg: Dictionary=row["config"].duplicate(true); cfg["id"]=fb["m_fabao_id"]
    _result_config=cfg.duplicate(true)
    _label(top,"idName",str(cfg["name"]),Vector2(290,30),25,_color(str(cfg["color"])))
    _sprite(top,"idLine","UIPlay/line2.png",Vector2(290,53))
    var portrait: Control=_portrait(top,"idHeadImage",Vector2(125,132),cfg,1,false,false,int(fb["m_level"]))
    var stars: TextureRect=_sprite(portrait,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2(5,80),Vector2(0,1))
    for i in range(6):
        var star: TextureRect=_sprite(stars,"idKaiFaLevel"+str(i+1),"UIIcon/kf_level_star.png",Vector2(0,stars.size.y-12*i),Vector2(0,1)); star.visible=i<int(fb["m_enchant_level"])
    var hit:=Button.new(); hit.name="idTargetTap"; hit.flat=true; hit.size=Vector2(110,110); portrait.add_child(hit); hit.pressed.connect(func():
        if not _modal_open(): close_requested.emit())
    _prop(top,"idPower","hp","威力:",str(int(floor(float(fb["power"])))),Vector2(300,82))
    _prop(top,"idSkill","def","效果:",str(contract["skills"].get(str(fb["skill"]),"")),Vector2(300,132))
    _prop(top,"idElemType","elem","类别:",str({"jp":"舰炮","fj":"飞机","gr":"干扰弹","yl":"鱼雷","hd":"护盾","dd":"导弹"}.get(fb["element_type"],"")),Vector2(300,182))
    var props: Control=_panel(outer,"idProps",Vector2(30,216),Vector2(580,161),"UIPlay/EquipList/dikuang2.png")
    for i in range(3):
        _locks.append(_button(props,"idLock"+str(i+1),"UIIcon/Enchant/small-unlock.png",Vector2(60,28+52*i),Vector2(50,50),Callable(self,"_lock").bind(i)))
        _labels["prop"+str(i)]=_label(props,"idEnchantProp"+str(i+1),"",Vector2(110,31+52*i),25,"FFFFFF",Vector2(0,0.5))
    _reset=_action(props,"idReset","调 整",Vector2(482,80.5),Callable(self,"_adjust"))
    _reset_block=_button(props,"idResetBlock","UIPlay/1px.png",Vector2(482,80.5),Vector2(174,68),Callable(self,"_adjust"))
    # idGold has empty source text; children offset from its left anchor.
    _sprite(props,"idGoldIcon","UIPlay/gold.png",Vector2(440,41))
    _labels["gold"]=_label(props,"idNeedGold","",Vector2(465,41),25,"FFFFFF",Vector2(0,0.5))
    var mat: Control=_panel(outer,"idMaterials",Vector2(30,382),Vector2(580,300),"UIPlay/di2.png")
    _labels["level"]=_label(mat,"idEnchantLevel","",Vector2(20,30),25,"FFEABD",Vector2(0,0.5))
    _sprite(mat,"idExpFrame","UIPlay/exp-k.png",Vector2(200,30))
    _bar_current=_progress(mat,"idFullExpProgress",Vector2(200,29)); _bar_preview=_progress(mat,"idExpProgress",Vector2(200,29))
    _labels["exp"]=_label(mat,"idProgressText","",Vector2(200,30),20,"FF0000"); _labels["exp"].modulate.a=200.0/255.0
    _max=_sprite(mat,"idLevelMax","UIPlay/FabaoEnchant/text-enchantlevelmax.png",Vector2(200,30))
    for i in range(3): _material(mat,i)
    var hidden: Control=_node(mat,"idItem4",Vector2.ZERO,Vector2.ZERO); hidden.hide()
    _sprite(mat,"idMaterialLine","UIPlay/line2.png",Vector2(290,193))
    _label(mat,"idMoney","消耗资源：",Vector2(180,215),25,"FFD15F",Vector2(0,0.5))
    _sprite(mat,"idMoneyIcon","UIPlay/prop-money.png",Vector2(320,215))
    _labels["money"]=_label(mat,"idNeedMoney","",Vector2(350,215),25,"FFFFFF",Vector2(0,0.5))
    _action(mat,"idEnchant","开 发",Vector2(398,260),Callable(self,"_enchant"))
    _action(mat,"idEnchantAuto","自动添加",Vector2(182,260),Callable(self,"_auto"),true)
    return _update()
func report() -> Dictionary:
    return {"projection":projection.duplicate(true),"selected":selected.duplicate(true),"locked":locked.duplicate(),"last_intent":last_intent,"reset_preview":_reset_preview.duplicate(true),"missing":missing.duplicate(),"gameplay_authorized":false,"master_blocked":14}

# Explicit detached visual fixture only. Not called by the actual Develop button,
# not a server callback and never changes fb, inventory or balances.
func preview_develop_result_fixture(final_level: int) -> bool:
    if not is_inside_tree() or _modal_open() or _result_config.is_empty(): return false
    var old_level: int=int(fb.get("m_enchant_level",-1))
    if old_level<0 or final_level<old_level or final_level>6: return false
    var preview: Control
    if final_level!=old_level:
        preview=DevelopResult.new()
        if not preview.call("configure",_result_config,fb,final_level):
            preview.free(); return false
        preview.hide()
        add_child(preview)
        _result_modal=preview
        preview.connect("close_requested",func():
            if is_instance_valid(_result_modal): _result_modal.queue_free()
            _result_modal=null
            last_intent="FIXTURE_RESULT_CLOSED_NO_WRITE")
    _result_pending=true
    _result_generation+=1
    var generation: int=_result_generation
    last_intent="FIXTURE_RESULT_DELAY_NO_WRITE"
    var timer: Tween=create_tween()
    timer.tween_interval(0.8)
    timer.tween_callback(func():
        if generation!=_result_generation or not is_inside_tree(): return
        _result_pending=false
        if final_level==old_level:
            last_intent="FIXTURE_DEVELOP_SUCCESS_NO_LEVEL_CHANGE"
        elif is_instance_valid(_result_modal):
            _result_modal.show()
            _result_modal.call("start_reveal")
            last_intent="FIXTURE_RESULT_VISIBLE_NO_WRITE")
    return true
