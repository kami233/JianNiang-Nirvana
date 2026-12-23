extends "res://scripts/original_brain/original_formal_research_detail_stage76b.gd"
# Isolated source projection inside formal project; never sends or consumes.
const ResearchRouteScript=preload("res://scripts/original_brain/original_research_route_contract_stage85c.gd")
const RecipeStateScript=preload("res://scripts/original_brain/original_research_recipe_stage76.gd")
const HighItemDetailScript=preload("res://scripts/original_brain/original_high_research_itemdesc_stage85d.gd")
const ITEM_METADATA_PATH="res://legacy_ui/original_brain/A8S_ORIGINAL_ITEM_RECIPE_CONTRACT.json"
var route_engine: RefCounted=ResearchRouteScript.new()
var state_engine: RefCounted=RecipeStateScript.new()
var route_session: Dictionary={}
var stock: Dictionary={}
var stock_verified: bool=false
var level_stock_verified: bool=false
var fixture_money_value: int=-1
var item_metadata: Dictionary={}
func configure_high_preview(target: int, quantities: Dictionary, complete: bool, qualified_levels: bool, fixture_money: int) -> bool:
    if not route_session.is_empty() or not route_engine.load_source() or not state_engine.load_source(): return false
    var s: Dictionary=route_engine.inspect_recipe(target)
    if not s.get("ok",false) or str(s["recipe"]["config"]["element_type"]) in ["xb","yb","tb"]: return false
    for key in quantities:
        var v: Variant=quantities[key]
        if not (v is int or v is float) or float(v)<0 or float(v)!=floor(float(v)): return false
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(ITEM_METADATA_PATH))
    if not raw is Dictionary or raw.get("item_metadata",{}).size()!=569: return false
    item_metadata=raw["item_metadata"]
    stock=quantities.duplicate(true); stock_verified=complete; level_stock_verified=complete and qualified_levels; fixture_money_value=fixture_money
    route_session=s
    return _rebuild_high()
func _owned(m: Dictionary, required_level: bool=false) -> int:
    if not stock_verified: return -1
    var key: String=str(int(m["item_id"]))
    if int(m["type"])==1:
        if required_level and not level_stock_verified: return -1
        key+=":"+str(int(m["item_level"]) if required_level else 1)
    return int(stock.get(key,0))
func _color(c: String) -> String:
    return str({"green":"66FE0A","white":"FFFFFF","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A"}.get(c,"FFFFFF"))
func _material_counts(n: Control, owned: int, required: int) -> void:
    var a: Label=_label(n,"idNum",("?" if owned<0 else str(owned))+"/",Vector2(50,125),24,"FFFFFF")
    _label(n,"idSecondNum",str(required),Vector2(a.position.x+a.size.x,125),24,"FFFFFF",Vector2(0,0.5))
func _high_material(p: Control,m: Dictionary,at: Vector2,idx: int) -> void:
    var n: Control=_node(p,"idItem"+str(idx),at-Vector2(55,55),Vector2(110,110))
    _sprite(n,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    if m.is_empty():
        n.set_meta("empty",true); return
    var mid: int=int(m["item_id"]); var typ: int=int(m["type"]); var own: int=_owned(m)
    n.set_meta("item_id",mid); n.set_meta("item_level",int(m["item_level"])); n.set_meta("required",int(m["num"])); n.set_meta("owned",own); n.set_meta("material_level_visible",false)
    var data: Dictionary=route_engine.catalog.get(str(mid),{}) if typ==1 else item_metadata.get(str(mid),{})
    if data.is_empty(): missing.append("MATERIAL_CONFIG:"+str(mid)); return
    var color: String=str(data["color"]); var scroll: bool=typ==2 and int(data.get("c_item_type",0))==16
    var ground: TextureRect=_sprite(n,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    if scroll: _sprite(ground,"idRecipeBg","UIPlay/item-scroll-back.png",Vector2(0,ground.size.y-10.0),Vector2(0,1))
    _sprite(n,"idHeadImage",("Fabaos/MiniFabaos/" if typ==1 or scroll else "Items/MiniItems/")+str(data["c_icon"])+".png",Vector2(55,55),Vector2(0.5,0.5),0.7 if scroll else 1.0)
    _sprite(n,"idColor","UIIcon/iconKuang/prop-"+color+".png",Vector2(55,55))
    if scroll: _sprite(n,"idRecipe","UIPlay/item-scroll.png",Vector2(53,54))
    elif typ==2: _sprite(n,"idRecipe","UIPlay/item-liang.png",Vector2(103.5,8.5),Vector2(1,0))
    var can_do: TextureRect=_sprite(n,"idCanDo","UIPlay/num-tip.png",Vector2(100,10))
    can_do.visible=typ==1 and level_stock_verified and state_engine.state(mid,stock,true)==3
    _material_counts(n,own,int(m["num"]))
    _hit(n,"idMaterialTap",Vector2(110,110),Callable(self,"_high_material_tap").bind(idx))
func _high_material_tap(idx: int) -> void:
    if _has_child_detail(): return
    var materials: Array=route_session["recipe"]["materials"]
    if idx<1 or idx>materials.size(): return
    var m: Dictionary=materials[idx-1]
    var step: Dictionary=route_engine.material_tap(route_session,idx,_owned(m),stock_verified)
    var mid: int=int(m["item_id"])
    if not step.get("ok",false): _intent(str(step.get("reason","BLOCKED")),mid); return
    match str(step["action"]):
        "DESCEND_RECIPE": _switch_high(step["session"])
        "ITEM_DETAIL": _open_material_detail(mid)
        "SELECT_EQUIPMENT_MATERIAL": _intent("SELECT_EQUIPMENT_MATERIAL_PREVIEW_ONLY",mid)
        _: _intent("MATERIAL_ROUTE_BLOCKED",mid)
func _open_material_detail(id: int) -> void:
    if _has_child_detail(): return
    var v: Control=HighItemDetailScript.new(); add_child(v)
    if not bool(v.call("configure_high_item",self,id)):
        remove_child(v); v.queue_free(); _intent("ITEMDESC_RESOURCE_BLOCKED",id); return
    child_detail=v; _intent("ITEMDESC_SOURCE_READONLY",id)
func _route_tap(idx: int) -> void:
    if _has_child_detail(): return
    var step: Dictionary=route_engine.select_visible(route_session,idx)
    if step.get("ok",false):
        route_selection_count+=1; _switch_high(step)
func _switch_high(s: Dictionary) -> void:
    # Defer rebuild until after the emitting button's event has unwound.
    call_deferred("_commit_high",s)
func _commit_high(s: Dictionary) -> void:
    if is_queued_for_deletion() or _has_child_detail(): return
    route_session=s.duplicate(true)
    if not _rebuild_high(): _intent("HIGH_RECIPE_RESOURCE_BLOCKED",int(s["current_id"]))
    else: _intent("SOURCE_ROUTE_SELECTED",int(s["current_id"]))
func _rebuild_high() -> bool:
    for child in get_children():
        remove_child(child); child.queue_free()
    child_detail=null; missing.clear()
    var row: Dictionary=route_session["recipe"].duplicate(true)
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
    if not raw is Dictionary: return false
    contract=raw
    var id: int=int(row["target_id"])
    bound=row; money=fixture_money_value; route_ids.assign(route_session["chain"]); selected_route_index=int(route_session["index"])
    body_font=_font(BODY); title_font=_font(TITLE); level_font=_font(LEVEL)
    if not missing.is_empty(): return false
    var shader:=Shader.new()
    shader.code="shader_type canvas_item; void fragment(){ vec4 c=COLOR; float g=dot(c.rgb,vec3(0.299,0.587,0.114)); COLOR=vec4(vec3(g),c.a); }"
    _gray=ShaderMaterial.new(); _gray.shader=shader
    name="NativePage_FabaoCreate_A11O5D"; size=Vector2(640,1138); mouse_filter=Control.MOUSE_FILTER_STOP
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
    source_satisfy=stock_verified
    var entries: Array=row["materials"]
    for idx in range(5):
        var m: Dictionary=entries[idx] if idx<entries.size() else {}
        _high_material(menu,m,Vector2(xs[idx],0),idx+1)
        if not m.is_empty(): source_satisfy=source_satisfy and _owned(m)>=int(m["num"])
    var warning: TextureRect=_sprite(materials,"idLvNotEnough","UIPlay/LvNotEnough.png",Vector2(68,96.5)); warning.hide()
    _sprite(warning,"idLvNotEnoughBlend","UIPlay/LvNotEnough-blend.png",warning.size*0.5)
    if not entries.is_empty():
        var first: Dictionary=entries[0]
        warning.visible=int(first["type"])==1 and level_stock_verified and _owned(first)>=int(first["num"]) and _owned(first,true)<int(first["num"])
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
    var button_label: Label=_label(create,"idText","研 制",Vector2(87,34),30,"FFFFFF",Vector2(0.5,0.5),title_font)
    button_label.position=Vector2.ZERO; button_label.size=create.size; button_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; button_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    var icon_bg: TextureRect=_sprite(summary,"idIconBackdrop","UIPlay/EquipList/qhzz_di.png",Vector2(290,200.5))
    var main: Control=_portrait(summary,"idMainFabao",icon_bg.position+Vector2(icon_bg.size.x*0.5+1.5,63.5),cfg,1.0,true,false,0)
    main.set_meta("virtual_level",1)
    _hit(main,"idTargetFabaoTap",Vector2(110,110),Callable(self,"_open_target_detail"))
    _label(summary,"idName",str(cfg["name"]),Vector2(290,15),25,_color(str(cfg["color"])),Vector2(0.5,0))
    _prop(summary,"idPower","hp","威力:",str(int(floor(float(cfg["power"])+float(cfg["power_grow"])))),Vector2(228,208.5))
    _prop(summary,"idSkill","def","效果:",str(contract["skills"].get(str(cfg["skill"]),"")),Vector2(228,248.5))
    _prop(summary,"idElemType","elem","类别:",str({"jp":"舰炮","fj":"飞机","gr":"干扰弹","yl":"鱼雷","hd":"护盾","dd":"导弹"}.get(cfg["element_type"],"")),Vector2(228,288.5))
    # Source truncates visible prefix to selected index.
    var track: TextureRect=_sprite(outer,"idRouteBackdrop","UIPlay/EquipList/huadao_di.png",Vector2(320,55))
    var scroll:=ScrollContainer.new(); scroll.name="idTabView"; scroll.position=Vector2(0,track.size.y-96.5); scroll.size=Vector2(550,94); scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER; scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; track.add_child(scroll)
    var cells:=HBoxContainer.new(); cells.name="idRouteCells"; cells.add_theme_constant_override("separation",0); scroll.add_child(cells)
    for idx in range(selected_route_index):
        var cell:=Control.new(); cell.name="UIFabaoCreateCell_"+str(idx+1); cell.custom_minimum_size=Vector2(137,88); cell.mouse_filter=Control.MOUSE_FILTER_IGNORE; cells.add_child(cell)
        var cell_cfg: Dictionary=route_engine.catalog[str(route_ids[idx])]
        _portrait(cell,"idSprite",Vector2(44,44),cell_cfg,0.8,false,idx+1==selected_route_index,1)
        _hit(cell,"idRouteTap",Vector2(88,88),Callable(self,"_route_tap").bind(idx+1))
        var arrow: TextureRect=_sprite(cell,"idJianTou","UIPlay/EquipList/arrow.png",Vector2(142,44),Vector2(1,0.5),0.7); arrow.scale.y=0.8/0.7; arrow.visible=idx+1<selected_route_index
    scroll.set_deferred("scroll_horizontal",int(route_session["scroll_x"]))
    _sprite(track,"idMaskLeft","UIPlay/EquipList/huadao_zhezhao.png",Vector2(-17,track.size.y*0.5))
    var right: TextureRect=_sprite(track,"idMaskRight","UIPlay/EquipList/huadao_zhezhao.png",Vector2(track.size.x+15,track.size.y*0.5)); right.flip_h=true
    return missing.is_empty()
func report() -> Dictionary:
    var r: Dictionary=super.report()
    r["visible_route_count"]=selected_route_index; r["scope"]="DETACHED_HIGH_RECIPE_PREVIEW"; r["stock_verified"]=stock_verified
    return r
