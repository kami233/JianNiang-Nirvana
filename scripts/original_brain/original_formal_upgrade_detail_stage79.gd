extends Control
signal close_requested
signal o8f_make_intent
var _o8f_enabled: bool=false
var _o8f_dispatching: bool=false
const Port=preload("res://scripts/original_brain/original_upgrade_projection_stage79.gd")
const BODY="res://legacy_res/UIFont/fzzy.ttf"
const TITLE="res://legacy_res/UIFont/a11g2/30haohan.fnt"
const LEVEL="res://legacy_res/UIFont/a11g2/20fangzheng.fnt"
const UpgradeItemDesc=preload("res://scripts/original_brain/original_upgrade_itemdesc_stage79b.gd")
var material_modal: Control
# A11M3: detached source child-list / confirmation session. No player writes.
const SelectionPort=preload("res://scripts/original_brain/original_upgrade_material_selection_stage79d.gd")
const MaterialSelector=preload("res://scripts/original_brain/original_upgrade_material_selector_stage79d.gd")
const MaterialConfigDesc=preload("res://scripts/original_brain/original_upgrade_material_config_itemdesc_stage79d.gd")
var _m3_inventory: Array=[]
var _m3_selected: Array=[]
var _m3_player_level: int=-1
var _m3_selector: Control
var _m3_confirm: Control
var _m3_hidden: Dictionary={}
var _m3_pending: Dictionary={}
var _m3_last_request: Dictionary={}
var body_font: Font
var title_font: Font
var level_font: Font
var material_font: Font
var missing: Array[String]=[]
var projection: Dictionary={}
var port: RefCounted=Port.new()
var last_intent: String=""
var gray: ShaderMaterial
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
    # Model/Base/NodeExtend.lua: CCLabelTTF.setColorByStr.
    return str({"green":"66FE0A","white":"BDFFF1","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A"}.get(c,"D9D9D9"))
func _panel(p: Control,id: String,xy: Vector2,wh: Vector2,rel: String) -> Control:
    var n: Control=_node(p,id,xy,wh)
    var bg:=NinePatchRect.new(); bg.texture=_tex(rel); bg.size=wh; bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: bg.set_patch_margin(side,8)
    n.add_child(bg); return n
func _portrait(p: Control,id: String,cfg: Dictionary,lv: int,enchant: int,at: Vector2,target: bool) -> void:
    var n: Control=_node(p,id,at-Vector2(55,55),Vector2(110,110))
    var color: String=str(cfg["color"])
    _sprite(n,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    var ground: TextureRect=_sprite(n,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    var icon: TextureRect=_sprite(n,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    var dev: TextureRect=_sprite(n,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2(5,80),Vector2(0,1)); dev.visible=enchant>=0
    for i in range(6):
        var star: TextureRect=_sprite(dev,"idKaiFaLevel"+str(i+1),"UIIcon/kf_level_star.png",Vector2(0,dev.size.y-12*i),Vector2(0,1)); star.visible=i<enchant
    var frame: TextureRect=_sprite(n,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
    if target:
        for t in [ground,icon,frame]: t.material=gray
    _sprite(n,"idType","UIIcon/EquipType/elem-"+str(cfg["element_type"])+".png",Vector2(107,3),Vector2(1,0))
    _label(n,"idLevel",str(lv),Vector2(18,96),20,"FFFFFF",Vector2(0.5,0.5),level_font)
    var gz: int=port.call("gz",int(cfg["id"]))
    var g: Label=_label(n,"idGaiZaoLevel","+"+str(gz),Vector2(105,96),20,"FFFFFF",Vector2(1,0.5),level_font); g.visible=gz>0
func _level_rich_line(parent: Label,is_target: bool) -> void:
    # CCLReader RichLabel has a top-anchor layout origin, not a Godot Label's
    # line box. Preserve the source descriptor; translate the visible inline
    # runs onto the parent TTF's first-line baseline. Native CCL RichLabel
    # internals are unavailable; this is an explicit single-line adapter.
    var prefix: Label=_label(parent,"idEquieLevelPrefix",str(1 if is_target else projection["level"])+"/",Vector2(parent.size.x,parent.size.y*0.5),25,"FFFBF0",Vector2(0,0.5))
    var suffix: Label=_label(parent,"idEquieLevel" if is_target else "idNowEquieLevel",str(projection["target_cap"] if is_target else projection["now_cap"]),Vector2(prefix.position.x+prefix.size.x,parent.size.y*0.5),25,"97FF52" if is_target else "FFFBF0",Vector2(0,0.5))
    parent.set_meta("source_richlabel",{"relative":"Right","x":0,"y":-18,"anchor":[0,1],"width":550,"height":0,"lineSpace":6,"autoHeight":true,"fontColor":"FECD93","adapter":"SINGLE_LINE_SHARED_TTF_BASELINE"})
    # Same font and size: ascent and descent cancel; center the line boxes.
    # Widths come from actual font minimum size, never a guessed text length.
    prefix.position=Vector2(parent.size.x,(parent.size.y-prefix.size.y)*0.5)
    suffix.position=Vector2(prefix.position.x+prefix.size.x,(parent.size.y-suffix.size.y)*0.5)
func _column(p: Control,cfg: Dictionary,center: Vector2,is_target: bool,enchant: int) -> void:
    var n: Control=_node(p,"Target" if is_target else "Current",center,Vector2.ZERO)
    _portrait(n,"idMainFabao" if is_target else "idNowFabao",cfg,1 if is_target else int(projection["level"]),-1 if is_target else enchant,Vector2(-10,0),is_target)
    _label(n,"idName" if is_target else "idNowName",str(cfg["name"]),Vector2(0,-88),25,_color(str(cfg["color"])))
    var l: Label=_label(n,"idEquieLevelLab" if is_target else "idNowEquieLevelLab","等级:",Vector2(-45,100),25,"FFEABD")
    _level_rich_line(l,is_target)
    var u: Label=_label(n,"idEquieUpgerLab" if is_target else "idNowEquieUpgerLab","改造:",Vector2(-45,145),25,"FFEABD")
    _label(u,"idEquieUpger" if is_target else "idNowEquieUpger","+"+str(port.call("gz",int(cfg["id"]))),Vector2(u.size.x,u.size.y*0.5),25,"FFFBF0",Vector2(0,0.5))
    var pow_l: Label=_label(n,"idPowerObjLab" if is_target else "idNowPowerObj","威  力:",Vector2(-15,190),25,"FFEABD",Vector2(1,0.5))
    var val: Label=_label(pow_l,"idPower" if is_target else "idNowPower",str(projection["old_power"]),Vector2(pow_l.size.x,pow_l.size.y*0.5),25,"F0FFFC" if is_target else "FFFBF0",Vector2(0,0.5))
    if is_target: _label(val,"idAddPower","+"+str(projection["power_delta"]),Vector2(val.size.x+3,val.size.y*0.5),25,"66FE0A",Vector2(0,0.5))
    var elem: String=str(cfg["element_type"])
    var rate: Label=_label(n,"idJNGaiLv" if is_target else "idNowJNGaiLv","定身释放率:" if elem=="yl" else "沉默释放率:",Vector2(-65,225),20,"FFEABD")
    var rate_key: String="rate2_target" if is_target else "rate2_now"
    _label(rate,"idJNGaiLvNum" if is_target else "idNowJNGaiLvNum",str(float(projection["edge"].get(rate_key,0))*100.0)+"%",Vector2(rate.size.x,rate.size.y*0.5),25,"FFFBF0",Vector2(0,0.5)); rate.visible=elem in ["yl","gr"]
func _material(p: Control,idx: int,at: Vector2) -> void:
    var n: Control=_node(p,"idItem"+str(idx),at-Vector2(55,55),Vector2(110,110))
    _sprite(n,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    if projection.get("multi_material",false):
        _multi_material(n,idx)
        return
    if idx!=1:
        n.set_meta("empty",true); return
    var m: Dictionary=projection["material"]; var cfg: Dictionary=projection["now"]
    n.set_meta("item_id",int(m["item_id"])); n.set_meta("required",int(m["num"])); n.set_meta("require_level",int(m["item_level"]))
    var col: String=str(cfg["color"])
    _sprite(n,"idGround","UIPlay/bj-"+col+".png",Vector2(55,55))
    _sprite(n,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    _sprite(n,"idColor","UIIcon/iconKuang/prop-"+col+".png",Vector2(55,55))
    _label(n,"idMaterialLevel",str(int(m["item_level"])),Vector2(25,94),20,"FFFFFF",Vector2(0.5,0.5),material_font)
    var gz: int=port.call("gz",int(m["item_id"]))
    var g: Label=_label(n,"idGaiZaoLevel","+"+str(gz),Vector2(105,96),20,"FFFFFF",Vector2(1,0.5),level_font); g.visible=gz>0
    var qty: Label=_label(n,"idNum",str(projection["candidates"].size())+"/",Vector2(50,125),24,"FFFFFF")
    _label(n,"idSecondNum",str(int(m["num"])),Vector2(qty.position.x+qty.size.x,125),24,"FFFFFF",Vector2(0,0.5))
    var tip: TextureRect=_sprite(n,"idCanDo","UIPlay/num-tip.png",Vector2(100,10)); tip.visible=projection["can_create_material"]
    # This phase preserves the material route intent, without pretending the selector is implemented.
    var hit:=Button.new(); hit.name="idMaterialTap"; hit.flat=true; hit.size=Vector2(110,110); hit.focus_mode=Control.FOCUS_NONE; n.add_child(hit)
    hit.pressed.connect(Callable(self,"_m3_open_material"))
func _multi_material(n: Control,idx: int) -> void:
    var mats: Array=projection["materials"]
    if idx>mats.size():
        n.set_meta("empty",true)
        return
    var m: Dictionary=mats[idx-1]; var cfg: Dictionary=m["item_config"]
    var id: int=int(m["item_id"]); var col: String=str(cfg["color"])
    n.set_meta("item_id",id); n.set_meta("required",int(m["num"])); n.set_meta("require_level",0); n.set_meta("owned",int(m["owned"]))
    var ground: TextureRect=_sprite(n,"idGround","UIPlay/bj-"+col+".png",Vector2(55,55))
    var scroll: bool=int(cfg["c_item_type"])==16
    if scroll: _sprite(ground,"idRecipeBg","UIPlay/item-scroll-back.png",Vector2(0,ground.size.y-10.0),Vector2(0,1))
    _sprite(n,"idHeadImage",("Fabaos/MiniFabaos/" if scroll else "Items/MiniItems/")+str(cfg["c_icon"])+".png",Vector2(55,55),Vector2(0.5,0.5),0.7 if scroll else 1.0)
    _sprite(n,"idColor","UIIcon/iconKuang/prop-"+col+".png",Vector2(55,55))
    if scroll: _sprite(n,"idRecipe","UIPlay/item-scroll.png",Vector2(53,54))
    else: _sprite(n,"idRecipe","UIPlay/item-liang.png",Vector2(103.5,8.5),Vector2(1,0))
    var qty: Label=_label(n,"idNum",str(m["owned"])+"/",Vector2(50,125),24,"FFFFFF")
    _label(n,"idSecondNum",str(int(m["num"])),Vector2(qty.position.x+qty.size.x,125),24,"FFFFFF",Vector2(0,0.5))
    var hit:=Button.new(); hit.name="idMaterialTap"; hit.flat=true; hit.size=Vector2(110,110); hit.focus_mode=Control.FOCUS_NONE; n.add_child(hit)
    hit.pressed.connect(func(): _open_upgrade_item(id))
func _open_upgrade_item(id: int) -> void:
    if is_instance_valid(material_modal) and not material_modal.is_queued_for_deletion(): return
    var v: Control=UpgradeItemDesc.new(); add_child(v)
    if not bool(v.call("configure_upgrade_item",self,id)):
        print("A11M1_ITEMDESC_BLOCKED "+JSON.stringify(v.get("resources_missing")))
        remove_child(v); v.queue_free(); last_intent="MATERIAL_ITEMDESC_RESOURCE_BLOCKED"; return
    material_modal=v; last_intent="MATERIAL_ITEMDESC_READONLY"
func configure(row: Dictionary,inv: Array,counts: Dictionary,level: int,money: int) -> bool:
    projection=port.call("project",row,inv,counts,level,money)
    if not projection.get("ok",false): return false
    _m3_inventory=inv.duplicate(true); _m3_selected.clear(); _m3_player_level=level
    body_font=_font(BODY); title_font=_font(TITLE); level_font=_font(LEVEL); material_font=_font("res://legacy_res/UIFont/zhujiemiantili20haowei.fnt")
    if not missing.is_empty(): return false
    var shader:=Shader.new(); shader.code="shader_type canvas_item; void fragment(){ vec4 c=COLOR; float g=dot(c.rgb,vec3(0.299,0.587,0.114)); COLOR=vec4(vec3(g),c.a); }"
    gray=ShaderMaterial.new(); gray.shader=shader
    name="NativePage_FabaoUpgrade_A11M"; size=Vector2(640,1138); mouse_filter=Control.MOUSE_FILTER_STOP
    _sprite(self,"idFullBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2(0,1138),Vector2(0,1))
    _sprite(self,"idFullWinTitleBack","UIPlay/fenjie/fenjieding.png",Vector2(320,0),Vector2(0.5,0))
    _label(self,"idFullWinTitle","装 备",Vector2(329,35),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    _button(self,"idWinClose","UIPlay/btn-back.png",Vector2(57,40),Vector2(65,72),func(): close_requested.emit())
    var outer: Control=_node(self,"UIFabaoUpgradeBody",Vector2(0,1138.0*(1.0-0.086)-688.0),Vector2(640,688))
    _sprite(outer,"idHanger","UIPlay/FormMain/FormMain_diao.png",Vector2(320,-30),Vector2(0.5,1))
    _sprite(outer,"idDecoration","UIDec/zs_diaojia.png",Vector2(320,0),Vector2(0.5,1))
    _sprite(outer,"idTitleSprite","UIPlay/beijing-title.png",Vector2(320,-33),Vector2(0.5,1))
    _label(outer,"idMainTitle","改 造",Vector2(320,-58),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    var top: Control=_panel(outer,"idComparison",Vector2(30,0),Vector2(580,380),"UIPlay/di2.png")
    _column(top,projection["now"],Vector2(165,120),false,int(row["fabao"].get("m_enchant_level",-1)))
    _column(top,projection["target"],Vector2(435,120),true,-1)
    var bottom: Control=_panel(outer,"idMaterialBlock",Vector2(30.5,385),Vector2(579,303),"UIPlay/di2.png")
    var menu: Control=_node(bottom,"idMaterials",Vector2(0,87.5),Vector2(579,110))
    var xs: Array=[68,179,290,400,511]
    for i in range(5): _material(menu,i+1,Vector2(xs[i],0))
    var warn: TextureRect=_sprite(bottom,"idLvNotEnough","UIPlay/LvNotEnough.png",Vector2(68,87.5)); warn.visible=projection["warning"]
    var blend: TextureRect=_sprite(warn,"idLvNotEnoughBlend","UIPlay/LvNotEnough-blend.png",warn.size*0.5)
    var mat:=CanvasItemMaterial.new(); mat.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD; blend.material=mat
    if warn.visible:
        var motion:=create_tween().set_loops(); motion.tween_property(warn,"position:y",warn.position.y-10,0.5); motion.tween_property(warn,"position:y",warn.position.y,0.5)
        var fade:=create_tween().set_loops(); blend.modulate.a=0; fade.tween_property(blend,"modulate:a",1.0,0.5); fade.tween_property(blend,"modulate:a",0.0,0.5)
    _sprite(bottom,"idMaterialLine","UIPlay/line2.png",Vector2(289.5,192))
    var ml: Label=_label(bottom,"idMoneyLB","消耗资源：",Vector2(179.5,216),25,"FFD15F",Vector2(0,0.5))
    _sprite(ml,"idMoneyIcon","UIPlay/prop-money.png",Vector2(140,ml.size.y*0.5))
    _label(ml,"idCostMoney",str(projection["cost"]),Vector2(170,ml.size.y*0.5),25,"FF0000" if money>=0 and money<int(projection["cost"]) else "FFFFFF",Vector2(0,0.5))
    var b: TextureButton=_button(bottom,"idFabaoCreate","UIPlay/btn-1-nor.png",Vector2(289.5,263),Vector2(174,68),Callable(self,"_request"))
    b.texture_pressed=_tex("UIPlay/btn-1-sel.png"); b.texture_disabled=_tex("UIPlay/btn-1-dis.png"); b.disabled=not bool(projection["satisfy"])
    _label(b,"idText","改 造",Vector2(87,34),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    return missing.is_empty()
func _m3_busy() -> bool:
    return (is_instance_valid(material_modal) and not material_modal.is_queued_for_deletion()) or is_instance_valid(_m3_selector) or is_instance_valid(_m3_confirm)
func _m3_open_material() -> void:
    if _m3_busy() or projection.get("multi_material",false): return
    var m: Dictionary=projection.get("material",{})
    var candidates: Array=projection.get("candidates",[])
    if int(m.get("type",0))!=1: return
    # UIFabaoUpgrade.UIMaterialItemBase_OnTap: assistants always use config
    # ItemDesc even when the inventory has candidates, never a 4-select page.
    if candidates.is_empty() or projection.get("assistant",false):
        var desc: Control=MaterialConfigDesc.new(); add_child(desc)
        if not bool(desc.call("configure_material_config",self,int(m["item_id"]),int(m["item_level"]))):
            print("A11M3_MATERIAL_CONFIG_BLOCKED "+JSON.stringify(desc.get("resources_missing")))
            remove_child(desc); desc.queue_free(); last_intent="MATERIAL_CONFIG_RESOURCE_BLOCKED"; return
        material_modal=desc; last_intent="MATERIAL_CONFIG_ITEMDESC_READONLY"; return
    var rows: Array=[]
    for c in candidates:
        var found: bool=false
        for original in _m3_inventory:
            if not original is Dictionary: continue
            var fb: Dictionary=original.get("fabao",{})
            if int(fb.get("m_fabao_inst_id",0))!=int(c["instance_id"]): continue
            var loc: Dictionary=original.get("location",{})
            var h: int=int(loc.get("card",0)) if loc.get("where","")=="EQUIPPED" else 0
            if int(fb.get("m_fabao_id",0))!=int(m["item_id"]) or int(fb.get("m_level",0))!=int(c["level"]) or h!=int(c["host"]): continue
            var r: Dictionary=original.duplicate(true); r["instance_id"]=int(c["instance_id"]); r["config"]=port.call("config",int(m["item_id"]))
            rows.append(r); found=true; break
        if not found: last_intent="MATERIAL_CANDIDATE_WITNESS_MISSING"; return
    var v: Control=MaterialSelector.new(); add_child(v)
    if not bool(v.call("configure",self,rows,_m3_selected,int(m["num"]))):
        print("A11M3_SELECTOR_RESOURCE_BLOCKED "+JSON.stringify(missing)); remove_child(v); v.queue_free(); last_intent="MATERIAL_SELECTOR_RESOURCE_BLOCKED"; return
    _m3_selector=v; _m3_hidden.clear()
    for child in get_children():
        if child!=v and child is CanvasItem:
            _m3_hidden[child]=child.visible; child.hide()
    last_intent="MATERIAL_SELECTOR_READONLY"
func _m3_close_selector(v: Control,commit: bool,ids: Array) -> void:
    if v!=_m3_selector or not is_instance_valid(v): return
    if commit:
        var plan: Dictionary=SelectionPort.resolve(projection,ids)
        if not plan.get("ok",false): last_intent="SELECTION_UNQUALIFIED"; return
        _m3_selected=ids.duplicate(); last_intent="MATERIAL_SELECTION_COMMITTED"
    else: last_intent="MATERIAL_SELECTION_CANCELLED"
    _m3_selector=null; v.hide(); remove_child(v); v.queue_free()
    for child in _m3_hidden:
        if is_instance_valid(child): child.visible=bool(_m3_hidden[child])
    _m3_hidden.clear()
func _m3a_scale9(p: Control,id: String,rel: String,xy: Vector2,wh: Vector2) -> NinePatchRect:
    # Cocos2d-x 2.2 initWithFile without explicit capInsets: 3x3 equal blocks.
    # CCLReader native overrides are not available; this is the explicit default adapter.
    var n:=NinePatchRect.new()
    n.name=id; n.texture=_tex(rel); n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null:
        var ts: Vector2=n.texture.get_size()
        var mx: int=int(floor(ts.x/3.0)); var my: int=int(floor(ts.y/3.0))
        n.set_patch_margin(SIDE_LEFT,mx); n.set_patch_margin(SIDE_RIGHT,mx)
        n.set_patch_margin(SIDE_TOP,my); n.set_patch_margin(SIDE_BOTTOM,my)
        print("A11M3A_SCALE9 "+JSON.stringify({"node":id,"texture":rel,"source_size":str(ts),"target_size":str(wh),"margins":[mx,my,mx,my]}))
    p.add_child(n); n.position=xy; n.size=wh
    return n

func _m3_show_confirmation(plan: Dictionary) -> bool:
    var modal:=Control.new(); modal.name="BigComfirm_A11M3"; modal.size=size; modal.mouse_filter=Control.MOUSE_FILTER_STOP; modal.z_index=500; add_child(modal)
    var cover: TextureRect=_sprite(modal,"idScreenCover","UIPlay/screencover.png",Vector2.ZERO,Vector2.ZERO); cover.size=size
    var panel: Control=_node(modal,"idDialog",(size-Vector2(534,400))*0.5,Vector2(534,400))
    _m3a_scale9(panel,"idDialogFrame","UIPlay/kb-scale.png",Vector2.ZERO,panel.size)
    # UIBigComfirm.Show(type=2): XML coordinates overwritten by Lua.
    var title_bg: TextureRect=_sprite(panel,"idBottomBack","UIPlay/biaotidikuang.png",Vector2(267,16),Vector2(0.5,1))
    _label(title_bg,"idTitleLab","提 示",title_bg.size*0.5,30,"FFFFFF",Vector2(0.5,0.5),title_font)
    var content_label: Label=_label(panel,"idContent","材料中的装备已经被装备,\n你确定改造吗？",Vector2(275,170),25,"FFFFFF")
    content_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; content_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    # This two-line message is the plain LabelTTF branch if its natural width <450.
    # Do not claim the unrelated RichLabel branch has been restored.
    var plain_ok: bool=content_label.size.x<450.0
    var deco: Control=_m3a_scale9(panel,"idBottomDecor","UIPlay/kb-scale_zs.png",Vector2(43,333.5),Vector2(448,57))
    deco.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var yes: TextureButton=_button(panel,"idOk","UIPlay/btn-1-nor.png",Vector2(177,362),Vector2(174,68),Callable(self,"_m3_close_confirmation").bind(true)); yes.texture_pressed=_tex("UIPlay/btn-1-sel.png")
    _label(yes,"idText","确 定",Vector2(87,34),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    var no: TextureButton=_button(panel,"idExtern","UIPlay/btn-1-nor.png",Vector2(357,362),Vector2(174,68),Callable(self,"_m3_close_confirmation").bind(false)); no.texture_pressed=_tex("UIPlay/btn-1-sel.png")
    _label(no,"idText","取 消",Vector2(87,34),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    _button(panel,"idCloseBtn","UIPlay/btn-closedlg.png",Vector2(483,14),Vector2(75,77),Callable(self,"_m3_close_confirmation").bind(false))
    if not missing.is_empty() or not plain_ok:
        remove_child(modal); modal.queue_free(); return false
    _m3_confirm=modal; _m3_pending=plan.duplicate(true); return true
func _m3_close_confirmation(accepted: bool) -> void:
    if not is_instance_valid(_m3_confirm): return
    var modal: Control=_m3_confirm; _m3_confirm=null
    modal.hide(); remove_child(modal); modal.queue_free()
    var now: Dictionary=SelectionPort.resolve(projection,_m3_selected)
    if accepted and now==_m3_pending and now.get("gate","")=="EQUIPPED_MATERIAL_CONFIRMATION_PENDING":
        _m3_last_request=now.duplicate(true); _m3_last_request["confirmed"]=true
        last_intent="EQUIPPED_CONFIRM_ACCEPTED_TRANSACTION_BLOCKED"
    elif accepted: last_intent="SELECTION_CHANGED_CONFIRMATION_BLOCKED"
    else: last_intent="EQUIPPED_MATERIAL_CONFIRMATION_CANCELLED"
    _m3_pending.clear()
    print("A11M3_CONFIRM "+last_intent+" sent=false")
func _request() -> void:
    if _m3_busy(): return
    var plan: Dictionary=SelectionPort.resolve(projection,_m3_selected)
    _m3_last_request=plan.duplicate(true)
    last_intent=str(plan.get("gate","UNQUALIFIED"))
    if last_intent=="EQUIPPED_MATERIAL_CONFIRMATION_PENDING" and not _m3_show_confirmation(plan): last_intent="EQUIPPED_CONFIRMATION_RESOURCE_BLOCKED"
    print("A11M_UPGRADE_INTENT "+JSON.stringify({"intent":last_intent,"recipe_id":projection["edge"]["recipe_id"],"sent":false,"gameplay_authorized":false}))
    if _o8f_enabled and not _o8f_dispatching and last_intent=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED":
        _o8f_dispatching=true
        o8f_make_intent.emit()
        _o8f_dispatching=false
func report() -> Dictionary:
    return {"projection":projection.duplicate(true),"last_intent":last_intent,"missing":missing.duplicate(),"gameplay_authorized":false,"master_blocked":14,"selected_material_ids":_m3_selected.duplicate(),"request_preview":_m3_last_request.duplicate(true)}
