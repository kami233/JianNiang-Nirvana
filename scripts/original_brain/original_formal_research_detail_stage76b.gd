extends Control
# XML/Lua-backed initial ordinary recipe detail. No inventory or network writes.
signal close_requested
signal o8f_make_intent
var _o8f_enabled: bool=false
var _o8f_dispatching: bool=false
const ItemDesc=preload("res://scripts/original_brain/original_research_itemdesc_stage76c.gd")
const FabaoProjection=preload("res://scripts/original_brain/original_formal_fabaodesc_projection_stage73.gd")
const FabaoView=preload("res://scripts/original_brain/original_formal_fabaodesc_view_stage73.gd")
var child_detail: Control
var selected_route_index: int=1
var route_selection_count: int=0
const SOURCE="res://legacy_ui/original_brain/A11J2_RESEARCH_DETAIL_SOURCE.json"
const BODY="res://legacy_res/UIFont/fzzy.ttf"
const TITLE="res://legacy_res/UIFont/a11g2/30haohan.fnt"
const LEVEL="res://legacy_res/UIFont/a11g2/20fangzheng.fnt"
var missing: Array[String]=[]
var bound: Dictionary={}
var contract: Dictionary={}
var money: int=-1
var route_ids: Array[int]=[]
var last_intent: Dictionary={}
var source_satisfy: bool=false
var body_font: Font
var title_font: Font
var level_font: Font
var _gray: ShaderMaterial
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
func _material(p: Control,m: Dictionary,at: Vector2,idx: int) -> void:
    var iid: String=str(int(m["item_id"]))
    var data: Dictionary=contract["materials"][iid]
    var n: Control=_node(p,"idItem"+str(idx),at-Vector2(55,55),Vector2(110,110))
    n.set_meta("item_id",int(iid)); n.set_meta("item_level",int(m["item_level"])); n.set_meta("required",int(m["num"])); n.set_meta("owned",int(m["display_owned"]))
    var color: String=str(data["color"])
    _button(n,"idMaterialTap","UIPlay/110x110card.png",Vector2(55,55),Vector2(110,110),func(): _open_material_detail(int(iid)))
    var ground: TextureRect=_sprite(n,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    var is_scroll: bool=int(data["item_type"])==16
    if is_scroll:
        _sprite(ground,"idRecipeBg","UIPlay/item-scroll-back.png",Vector2(0,ground.size.y-10.0),Vector2(0,1))
    _sprite(n,"idHeadImage",("Fabaos/MiniFabaos/" if is_scroll else "Items/MiniItems/")+str(data["icon"])+".png",Vector2(55,55),Vector2(0.5,0.5),0.7 if is_scroll else 1.0)
    _sprite(n,"idColor","UIIcon/iconKuang/prop-"+color+".png",Vector2(55,55))
    if is_scroll: _sprite(n,"idRecipe","UIPlay/item-scroll.png",Vector2(53,54))
    else: _sprite(n,"idRecipe","UIPlay/item-liang.png",Vector2(103.5,8.5),Vector2(1,0))
    # SetTwoNum: first label remains centered at x=50, second follows its measured width.
    var a: Label=_label(n,"idNum",str(int(m["display_owned"]))+"/",Vector2(50,125),24,"FFFFFF")
    _label(n,"idSecondNum",str(int(m["num"])),Vector2(a.position.x+a.size.x,125),24,"FFFFFF",Vector2(0,0.5))
    n.set_meta("material_level_visible",false)
func enable_o8f_make(source_authorized: bool=false) -> void:
    var button: BaseButton=find_child("idFabaoCreate",true,false) as BaseButton
    _o8f_enabled=source_authorized and source_satisfy and money>=int(bound.get("money",0)) and int(bound.get("state",0))==3 and int(bound.get("show",0))==1
    if _o8f_enabled and is_instance_valid(button): button.disabled=false
func _intent(kind: String,id: int) -> void:
    last_intent={"route":kind,"id":id,"authorized":false}
    print("A11J2_READONLY_INTENT "+JSON.stringify(last_intent))
    if _o8f_enabled and not _o8f_dispatching and kind=="CREATE_TRANSACTION_BLOCKED" and id==int(bound.get("target_id",0)) and not _has_child_detail():
        _o8f_dispatching=true
        o8f_make_intent.emit()
        _o8f_dispatching=false
func _has_child_detail() -> bool:
    return is_instance_valid(child_detail) and not child_detail.is_queued_for_deletion()
func _open_material_detail(id: int) -> void:
    if _has_child_detail():
        _intent("ITEMDESC_ALREADY_OPEN",id)
        return
    var v: Control=ItemDesc.new()
    add_child(v)
    if not bool(v.call("configure_research_item",self,id)):
        print("A11J3_ITEMDESC_RESOURCE_BLOCKED "+JSON.stringify(v.get("resources_missing")))
        remove_child(v); v.queue_free(); _intent("ITEMDESC_RESOURCE_BLOCKED",id); return
    child_detail=v
    _intent("ITEMDESC_SOURCE_READONLY",id)
func _close_child_detail() -> void:
    if is_instance_valid(child_detail):
        child_detail.hide()
        if child_detail.get_parent()==self: remove_child(child_detail)
        child_detail.queue_free()
    child_detail=null
func _open_target_detail() -> void:
    if _has_child_detail(): return
    var id: int=int(bound.get("target_id",0))
    # A11O5 qualified catalog renderer verifies canonical config and resources.
    var d: Dictionary=FabaoProjection.new().call("project_config",id,1,0)
    if not d.get("ok",false) or d.get("gameplay_authorized",true):
        _intent("FABAO_DESC_SOURCE_BLOCKED",id); return
    var v: Control=FabaoView.new(); add_child(v)
    if not bool(v.call("configure",d)):
        remove_child(v); v.queue_free(); _intent("FABAO_DESC_RESOURCE_BLOCKED",id); return
    v.z_index=400; child_detail=v
    v.connect("close_requested",Callable(self,"_close_child_detail"))
    _intent("FABAO_DESC_CONFIG_PREVIEW",id)
func _route_tap(idx: int) -> void:
    # Base recipes currently expose exactly one source route cell. No result
    # packet or gear-material branch may fabricate an unlocked second cell.
    if _has_child_detail() or idx!=1 or route_ids.size()!=1: return
    selected_route_index=idx
    var bar: ScrollContainer=find_child("idTabView",true,false) as ScrollContainer
    if bar!=null: bar.scroll_horizontal=0
    var cell: Node=find_child("UIFabaoCreateCell_1",true,false)
    if cell!=null:
        var selected: CanvasItem=cell.find_child("idSelect",true,false) as CanvasItem
        if selected!=null: selected.show()
    route_selection_count+=1
    _intent("SOURCE_ROUTE_SELECTED",route_ids[0])
func _hit(parent: Control,id: String,wh: Vector2,action: Callable) -> void:
    var b:=Button.new(); b.name=id; b.flat=true; b.focus_mode=Control.FOCUS_NONE; b.size=wh; b.mouse_filter=Control.MOUSE_FILTER_STOP; parent.add_child(b); b.pressed.connect(action)
func _route(id: int) -> Array[int]:
    # SCFabao.getFabaoCreatList ordinary branch, decimal positions 2/7.
    var result: Array[int]=[id]
    var caps: Array[int]=[0,2,3,4,5]
    var quality: int=int(str(id).substr(1,1))
    var gz: int=int(str(id).substr(6,1))
    var cursor: int=id
    for k in range(quality,1,-1):
        for j in range(gz,0,-1):
            cursor-=100; result.append(cursor)
        cursor-=10000000
        var next_quality: int=int(str(cursor).substr(1,1))
        if next_quality<1 or next_quality>5: break
        gz=caps[next_quality-1]
        cursor+=100*gz
    return result
func configure(row: Dictionary,fixture_money: int) -> bool:
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
    if not raw is Dictionary: return false
    contract=raw
    var id: int=int(row.get("target_id",0))
    var allowed: bool=false
    for key in contract.get("default_ids",[]):
        if int(key)==id: allowed=true
    if not allowed or int(row.get("state",0)) not in [2,3] or row.get("transaction_authorized",true) or row.get("materials",[]).size()!=5: return false
    for m in row["materials"]:
        if int(m.get("type",-1))!=2 or m.get("display_owned")==null or not contract["materials"].has(str(int(m["item_id"]))): return false
    bound=row.duplicate(true); money=fixture_money; route_ids=_route(id)
    body_font=_font(BODY); title_font=_font(TITLE); level_font=_font(LEVEL)
    if not missing.is_empty(): return false
    var shader:=Shader.new()
    shader.code="shader_type canvas_item; void fragment(){ vec4 c=COLOR; float g=dot(c.rgb,vec3(0.299,0.587,0.114)); COLOR=vec4(vec3(g),c.a); }"
    _gray=ShaderMaterial.new(); _gray.shader=shader
    name="NativePage_FabaoCreate_A11J2"; size=Vector2(640,1138); mouse_filter=Control.MOUSE_FILTER_STOP
    var cfg: Dictionary=row["config"]
    _sprite(self,"idFullBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2(0,1138),Vector2(0,1))
    _sprite(self,"idFullWinTitleBack","UIPlay/fenjie/fenjieding.png",Vector2(320,0),Vector2(0.5,0))
    _label(self,"idFullWinTitle","装 备",Vector2(329,35),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    _button(self,"idWinClose","UIPlay/btn-back.png",Vector2(57,40),Vector2(65,72),func(): close_requested.emit())
    var outer: Control=_node(self,"UIFabaoCreateBody",Vector2(0,1138.0*0.90625-688.0),Vector2(640,688))
    _sprite(outer,"idHanger","UIPlay/FormMain/FormMain_diao.png",Vector2(320,-30),Vector2(0.5,1))
    _sprite(outer,"idDecoration","UIDec/zs_diaojia.png",Vector2(320,0),Vector2(0.5,1))
    _sprite(outer,"idTitleSprite","UIPlay/beijing-title.png",Vector2(320,-33),Vector2(0.5,1))
    _label(outer,"idMainTitle","装备研制",Vector2(320,-58),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    var summary: Control=_node(outer,"idSummary",Vector2(30,110),Vector2(580,587))
    var panel:=NinePatchRect.new(); panel.name="idPanel"; panel.texture=_tex("UIPlay/di2.png"); panel.size=summary.size; panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: panel.set_patch_margin(side,8)
    summary.add_child(panel)
    var materials: Control=_node(summary,"idMaterialBlock",Vector2(0,280),Vector2(580,307))
    var menu: Control=_node(materials,"idMaterials",Vector2(0,96.5),Vector2(580,110))
    var xs: Array=[68,179,290,400,511]
    source_satisfy=true
    for idx in range(5):
        var m: Dictionary=row["materials"][idx]
        _material(menu,m,Vector2(xs[idx],0),idx+1)
        source_satisfy=source_satisfy and int(m["display_owned"])>=int(m["num"])
    var warning: TextureRect=_sprite(materials,"idLvNotEnough","UIPlay/LvNotEnough.png",Vector2(68,96.5)); warning.hide()
    _sprite(warning,"idLvNotEnoughBlend","UIPlay/LvNotEnough-blend.png",warning.size*0.5)
    _sprite(materials,"idMaterialLine","UIPlay/line2.png",Vector2(290,192))
    var cost: Label=_label(materials,"idMoneyLB","消耗资源：",Vector2(180,222),25,"FFD15F",Vector2(0,0.5))
    _sprite(materials,"idMoneyIcon","UIPlay/prop-money.png",Vector2(320,222))
    _label(materials,"idCostMoney",str(int(row["money"])),Vector2(350,222),25,"FF0000" if money>=0 and money<int(row["money"]) else ("FFFFFF" if money>=0 else "FFFBF0"),Vector2(0,0.5))
    var create: TextureButton=_button(materials,"idFabaoCreate","UIPlay/btn-1-nor.png",Vector2(290,267),Vector2(174,68),func(): _intent("CREATE_TRANSACTION_BLOCKED",id))
    create.texture_pressed=_tex("UIPlay/btn-1-sel.png"); create.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    create.set_meta("source_enabled",source_satisfy); create.set_meta("transaction_authorized",false)
    # Keep actual transaction blocked, but preserve the source ready/shortage appearance.
    if not source_satisfy: create.texture_normal=create.texture_disabled
    create.disabled=true
    if source_satisfy: create.texture_disabled=create.texture_normal
    _label(create,"idText","研 制",Vector2(87,34),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    var icon_bg: TextureRect=_sprite(summary,"idIconBackdrop","UIPlay/EquipList/qhzz_di.png",Vector2(290,200.5))
    var main: Control=_portrait(summary,"idMainFabao",icon_bg.position+Vector2(icon_bg.size.x*0.5+1.5,63.5),cfg,1.0,true,false,0)
    main.set_meta("virtual_level",1)
    _hit(main,"idTargetFabaoTap",Vector2(110,110),Callable(self,"_open_target_detail"))
    _label(summary,"idName",str(cfg["name"]),Vector2(290,15),25,_color(str(cfg["color"])),Vector2(0.5,0))
    _prop(summary,"idPower","hp","威力:",str(int(floor(float(cfg["power"])+float(cfg["power_grow"])))),Vector2(228,208.5))
    _prop(summary,"idSkill","def","效果:",str(contract["skills"].get(str(cfg["skill"]),"")),Vector2(228,248.5))
    _prop(summary,"idElemType","elem","类别:",str({"jp":"舰炮","fj":"飞机","gr":"干扰弹","yl":"鱼雷","hd":"护盾","dd":"导弹"}.get(cfg["element_type"],"")),Vector2(228,288.5))
    # Route bar: source UpdateTabView sets count=1 on entry. Do not fabricate higher-stage completion.
    var track: TextureRect=_sprite(outer,"idRouteBackdrop","UIPlay/EquipList/huadao_di.png",Vector2(320,55))
    var scroll:=ScrollContainer.new(); scroll.name="idTabView"; scroll.position=Vector2(0,track.size.y-96.5); scroll.size=Vector2(550,94); scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER; scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; track.add_child(scroll)
    var cells:=HBoxContainer.new(); cells.name="idRouteCells"; cells.add_theme_constant_override("separation",0); scroll.add_child(cells)
    var cell:=Control.new(); cell.name="UIFabaoCreateCell_1"; cell.custom_minimum_size=Vector2(137,88); cell.mouse_filter=Control.MOUSE_FILTER_IGNORE; cells.add_child(cell)
    _portrait(cell,"idSprite",Vector2(44,44),cfg,0.8,false,true,1)
    _hit(cell,"idRouteTap",Vector2(88,88),Callable(self,"_route_tap").bind(1))
    var arrow: TextureRect=_sprite(cell,"idJianTou","UIPlay/EquipList/arrow.png",Vector2(142,44),Vector2(1,0.5),0.7); arrow.scale.y=0.8/0.7; arrow.hide()
    _sprite(track,"idMaskLeft","UIPlay/EquipList/huadao_zhezhao.png",Vector2(-17,track.size.y*0.5))
    var right: TextureRect=_sprite(track,"idMaskRight","UIPlay/EquipList/huadao_zhezhao.png",Vector2(track.size.x+15,track.size.y*0.5)); right.flip_h=true
    return missing.is_empty()
func report() -> Dictionary:
    return {"ok":missing.is_empty(),"id":int(bound.get("target_id",0)),"route_ids":route_ids.duplicate(),"visible_route_count":1,"selected_route_index":selected_route_index,"route_selection_count":route_selection_count,"source_satisfy":source_satisfy,"money":money,"gameplay_authorized":false,"master_blocked":14,"missing":missing.duplicate()}
