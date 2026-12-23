extends "res://scripts/original_brain/original_growth_label_source_stage93.gd"
# Original UICardUpgrade / UIMaterialItemBase, one admitted recipe only.
signal request_issued(intent: Dictionary)
var owner93: RefCounted
var generation93: int=0
var token93: String=""
var state93: Dictionary={}
var selected93: int=0
var candidates93: Array=[]
var request93: Dictionary={}
var quote93: Dictionary={}
var published93: bool=false
var panel93: Control
var picker93: Control
var result93: Control
var cfg93: Dictionary={}
var newcfg93: Dictionary={}
var lv93: int=2
var recipe93: int=10987
var cost93: int=3000
var main_cfg93: int=156502004
var target_cfg93: int=156502104
var material_cfg93: Dictionary={}
var generic93: bool=false
var main_iid93: int=905
var material_id93: int=156502004
var material_level93: int=1
var item_ids93: Array=[]
var item_needs93: Dictionary={}
const GROWTH_ITEM_META93={"331000001":{"name":"铁板","color":"blue","c_icon":"331000001"},"331000002":{"name":"柴油轮机","color":"blue","c_icon":"331000002"},"331000003":{"name":"警戒雷达","color":"blue","c_icon":"331000003"},"331000004":{"name":"四叶螺旋桨","color":"blue","c_icon":"331000004"},"341000001":{"name":"钢板","color":"purple","c_icon":"341000001"},"341000002":{"name":"燃气轮机","color":"purple","c_icon":"341000002"},"341000003":{"name":"炮瞄雷达","color":"purple","c_icon":"341000003"},"341000004":{"name":"涵道螺旋桨","color":"purple","c_icon":"341000004"},"351000001":{"name":"合金板","color":"orange","c_icon":"351000001"},"351000002":{"name":"柴燃轮机","color":"orange","c_icon":"351000002"},"351000003":{"name":"制导雷达","color":"orange","c_icon":"351000003"},"351000004":{"name":"大侧斜螺旋桨","color":"orange","c_icon":"351000004"}}
const GROWTH_COLORS93={"white":"FFFFFF","green":"66FE0A","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A"}
func _name_color93(cfg: Dictionary) -> String:
    return str(GROWTH_COLORS93.get(str(cfg["color"]),"FFFFFF")) if generic93 else "FE8A01"
var attrs_old93: Array=[]
var attrs_new93: Array=[]
const MATERIAL_IDS=[351000001,351000002,351000003,351000004]
const MATERIAL_NAMES=["合金板","柴燃轮机","制导雷达","大侧斜螺旋桨"]
func _head93() -> Dictionary: return owner93.call("account_view")
func _fresh93() -> bool:
    var v: Dictionary=_head93()
    return int(v.get("generation",0))==generation93 and str(v.get("token",""))==token93
func _row93(iid: int) -> Dictionary:
    for c in state93["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func _form93(iid: int) -> int:
    for form in state93["forms"]:
        for slot in form["m_slots"]:
            if int(slot["m_card_inst_id"])==iid: return int(form["m_form_idx"])
    return -1
func _packet93(iid: int) -> Dictionary:
    return {"m_forms":[],"m_main_card_inst_id":main_iid93,"m_make_item":{"m_card_inst_id":[iid,main_iid93],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":recipe93}}
func _offer93(iid: int) -> Dictionary:
    if iid==0 or not _fresh93(): return {}
    return owner93.call("growth93_d4_quote" if generic93 else "evolve93_quote",_packet93(iid),generation93,token93)
func _read93() -> bool:
    var h: Dictionary=_head93()
    if h.is_empty() or h.get("real_player_bound",true) or int(h.get("master_blocked",0))!=14: return false
    generation93=int(h["generation"]);token93=str(h["token"]);state93=h["state"].duplicate(true)
    if generic93:
        var source_spec: Dictionary=owner93.call("growth93_d4_spec",main_iid93)
        if source_spec.get("kind")!="evolve": return false
        recipe93=int(source_spec["recipe_id"]);cost93=int(source_spec["money"]);main_cfg93=int(source_spec["main"]);target_cfg93=int(source_spec["target"])
        material_id93=int(source_spec["material_cfg"]);material_level93=int(source_spec["material_level"]);item_needs93=source_spec["items"].duplicate(true)
        item_ids93=item_needs93.keys();item_ids93.sort()
        if item_ids93.size()!=4: return false
        for key in item_ids93:
            if not GROWTH_ITEM_META93.has(str(key)): return false
    elif generation93!=102:
        var spec: Dictionary=owner93.call("evolve93_c3_spec",generation93)
        if spec.is_empty(): return false
        recipe93=int(spec["recipe_id"]);cost93=int(spec["cost"]);main_cfg93=int(spec["main"]);target_cfg93=int(spec["target"])
    var c: Dictionary=_row93(main_iid93)
    if int(c.get("m_card_id",0))!=main_cfg93 or int(c.get("m_NowDamagedState",3))==3: return false
    var cat: RefCounted=Catalog.new()
    cfg93=cat.call("config","Cards",main_cfg93);newcfg93=cat.call("config","Cards",target_cfg93);material_cfg93=cat.call("config","Cards",material_id93)
    if cfg93.is_empty() or newcfg93.is_empty(): return false
    lv93=int(c["m_level"]);candidates93=[];attrs_old93=[];attrs_new93=[]
    for key in ["hp","att","def"]:
        attrs_old93.append(int(cfg93[key])+lv93*int(cfg93[key+"_grow"]));attrs_new93.append(int(newcfg93[key])+lv93*int(newcfg93[key+"_grow"]))
    for r in state93["cards"]:
        var iid: int=int(r["m_card_inst_id"])
        if iid!=main_iid93 and int(r["m_card_id"])==material_id93 and int(r["m_level"])>=material_level93: candidates93.append(iid)
    candidates93.sort_custom(func(a: int,b: int): return int(_row93(a)["m_level"])>int(_row93(b)["m_level"]) if int(_row93(a)["m_level"])!=int(_row93(b)["m_level"]) else a<b)
    return true
func bind_evolve(owner: RefCounted,iid: int) -> bool:
    if owner==null or OS.get_environment("JN_O13_STAGE93C2_EXPLICIT_TEST")!="1": return false
    generic93=OS.get_environment("JN_O13_STAGE93D6A_EXPLICIT_TEST")=="1" and owner.call("growth93_d4_spec",iid).get("kind")=="evolve"
    if not generic93 and iid!=905: return false
    main_iid93=iid;owner93=owner
    if not generic93:
        item_ids93=MATERIAL_IDS.duplicate();item_needs93={}
        for key in item_ids93: item_needs93[str(key)]=5
    if not _read93(): return false
    name="NativePage_CardUpgrade_93C2";size=Vector2(640,1138);mouse_filter=Control.MOUSE_FILTER_STOP
    _render93();return _missing.is_empty()
func _node93(p: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    var n:=Control.new();n.name=id;n.position=xy;n.size=wh;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;p.add_child(n);return n
func _nine93(p: Control,id: String,asset: String,xy: Vector2,wh: Vector2,margin: int=18) -> NinePatchRect:
    var n:=NinePatchRect.new();n.name=id;n.texture=_tex(asset);n.position=xy;n.size=wh;n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: n.set_patch_margin(side,margin)
    p.add_child(n);return n
func _l93(p: Control,id: String,t: String,xy: Vector2,wh: Vector2,fs: int,col: String="FFCD93",centered: bool=false) -> Label:
    return _label(p,id,t,xy,wh,fs,col,"",centered)
func _win93(p: Control,title_text: String) -> void:
    _nine93(p,"idMidSprite","UIPlay/beijing-mid.png",Vector2.ZERO,p.size,45)
    var title: TextureRect=_sprite(p,"idTitleSprite","UIPlay/beijing-title.png",Vector2.ZERO);title.position=Vector2(320-title.size.x*0.5,-59)
    _sprite(p,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    _label(p,"idMainTitle",title_text,Vector2(120,-55),Vector2(410,56),30,"FFFFFF","UIFont/a11g2/30haohan.fnt",true)
func _btn93(p: Control,id: String,t: String,xy: Vector2,action: Callable) -> TextureButton:
    var b: TextureButton=_button(p,id,"UIPlay/btn-1-nor.png",xy,Vector2(174,68),action)
    b.texture_pressed=_tex("UIPlay/btn-1-sel.png");b.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    _label(b,"idText",t,Vector2.ZERO,b.size,30,"FFFFFF","UIFont/a11g2/30haohan.fnt",true);return b
func _large93(p: Control,id: String,cfg: Dictionary,center: Vector2,gray: bool) -> Control:
    var n: Control=_node93(p,id,center-Vector2(95,120),Vector2(190,240));n.set_meta("cfg",int(cfg["id"]))
    var color: String=str(cfg["color"]);var c:=Vector2(95,120)
    _sprite(n,"idBack","UIQuality/card_backg_"+color+".png",c,0.63)
    var art: Texture2D=_tex("Cards/Alats/"+str(cfg["c_icon"])+"_0.png")
    if art!=null:
        var at:=AtlasTexture.new();at.atlas=art;at.region=Rect2(art.get_width()*0.5-96,art.get_height()*0.5-350,180,260)
        var pic:=TextureRect.new();pic.name="idHeadImg";pic.texture=at;pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;pic.size=Vector2(180,260);pic.position=Vector2(5,-13);pic.mouse_filter=Control.MOUSE_FILTER_IGNORE;n.add_child(pic)
        if gray:
            var sh:=Shader.new();sh.code="shader_type canvas_item; void fragment(){vec4 c=COLOR; float g=dot(c.rgb,vec3(0.299,0.587,0.114)); COLOR=vec4(vec3(g),c.a);}";var mat:=ShaderMaterial.new();mat.shader=sh;pic.material=mat
    _sprite(n,"idColor","UIQuality/colorB-"+color+".png",c,0.63)
    _sprite(n,"idProfession","UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(24,4))
    for i in range(mini(5,int(cfg["c_star"]))): _sprite(n,"idStarCon"+str(i+1),"UIPlay/CardList/star-nor.png",Vector2(27,42+i*28))
    return n
func _small93(p: Control,id: String,asset: String,center: Vector2,action: Callable,color: String="orange") -> TextureButton:
    var n: TextureButton=_button(p,id,"UIPlay/110x110card.png",center,Vector2(110,110),action)
    _sprite(n,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55));_sprite(n,"idHeadImage",asset,Vector2(55,55));_sprite(n,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55));return n
func _prop93(p: Control,id: String,key: int,v: int,xy: Vector2) -> void:
    var n: Control=_node93(p,id,xy,Vector2(220,34));_sprite(n,"idType",["UIPlay/card_hp.png","UIPlay/prop-att.png","UIPlay/card_def.png"][key],Vector2.ZERO)
    _l93(n,"idValue",["血量：","攻击：","防御："][key]+str(v),Vector2(35,-18),Vector2(210,36),24)
func _render93() -> void:
    if is_instance_valid(panel93): remove_child(panel93);panel93.queue_free()
    panel93=_node93(self,"UICardUpgrade",Vector2(0,275),Vector2(640,780));panel93.mouse_filter=Control.MOUSE_FILTER_STOP
    var p: Control=panel93;_win93(p,"突    破")
    var back: TextureButton=_button(p,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),func():
        if request93.is_empty(): close_requested.emit())
    back.disabled=not request93.is_empty()
    var top: Control=_node93(p,"idDescViewTop",Vector2(34,40),Vector2(572,430))
    _sprite(top,"idLeftBack","UIPlay/CardUpgrade/di.png",Vector2(144,215));_sprite(top,"idRightBack","UIPlay/CardUpgrade/di.png",Vector2(428,215))
    if not published93:
        _large93(top,"idMainCard",cfg93,Vector2(141,181),false)
        _l93(top,"idName",str(cfg93["name"]),Vector2(11,-5),Vector2(260,36),26,_name_color93(cfg93),true)
        _l93(top,"idLevel","Lv."+str(lv93)+"/"+str(int(cfg93["level_max"])),Vector2(97,277),Vector2(200,36),24,"FFFFFF")
        for i in range(3): _prop93(top,["idHp","idAtt","idDef"][i],i,int(attrs_old93[i]),Vector2(56,343+i*35))
    _large93(top,"idNewMainCard",newcfg93,Vector2(431,181),not published93)
    _l93(top,"idNewName",str(newcfg93["name"]),Vector2(301,-5),Vector2(260,36),26,_name_color93(newcfg93),true)
    var level: Label=_l93(top,"idNewLevel","Lv."+str(lv93)+"/",Vector2(389,277),Vector2(180,36),24,"FFFFFF")
    var width_lv: float=level.get_theme_font("font").get_string_size(level.text,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
    _l93(top,"idNewLevelMax",str(int(newcfg93["level_max"])),Vector2(389+width_lv,277),Vector2(80,36),24,"01FE0D")
    for i in range(3): _prop93(top,["idNewHp","idNewAtt","idNewDef"][i],i,int(attrs_new93[i]),Vector2(346,343+i*35))
    _sprite(top,"idArrow","UIPlay/CardUpgrade/arrow.png",Vector2(286,215))
    var area: Control=_node93(p,"idMaterials",Vector2(39,490),Vector2(562,200));_nine93(area,"idMaterialBack","UIPlay/k-scale.png",Vector2.ZERO,Vector2(562,170))
    if not published93:
        for i in range(5):
            var center:=Vector2(70+105*i,80)
            var item_key: String=str(item_ids93[i-1]) if i!=0 else ""
            var meta: Dictionary=GROWTH_ITEM_META93.get(item_key,{})
            var asset: String="Cards/head/"+str(material_cfg93["c_icon"])+".png" if i==0 else "Items/MiniItems/"+str(meta.get("c_icon",item_key))+".png"
            var material_color: String=(str(material_cfg93["color"]) if i==0 else str(meta.get("color","orange"))) if generic93 else "orange"
            var action: Callable=_open_picker93
            if i!=0: action=func(): pass
            var cell: TextureButton=_small93(area,"idItem"+str(i+1),asset,center,action,material_color)
            cell.set_meta("item_id",material_id93 if i==0 else int(item_key));cell.disabled=i!=0 or not request93.is_empty()
            if i!=0: cell.tooltip_text=str(meta.get("name",MATERIAL_NAMES[i-1]))+"（物品详情入口待接线）"
            var count: int=candidates93.size() if i==0 else int(state93["resources"]["items"].get(item_key,0));var needed: int=1 if i==0 else int(item_needs93[item_key])
            _l93(area,"idNum"+str(i+1),str(count)+"/"+str(needed),center+Vector2(-49,52),Vector2(98,36),24,"FFFFFF",true)
        var actual: int=selected93 if selected93!=0 else (int(candidates93[0]) if not candidates93.is_empty() else 0)
        quote93=_offer93(actual)
    else:
        quote93={}
        for i in range(5): _sprite(area,"idEmptyItem"+str(i+1),"UIPlay/110x110card.png",Vector2(70+105*i,80))
    _l93(p,"idCostTitle","消耗资源：",Vector2(190,672),Vector2(160,36),26,"4FFF46")
    _sprite(p,"idMoneyIcon","UIPlay/prop-money.png",Vector2(350,690))
    _l93(p,"idCostMoney",str(cost93),Vector2(370,672),Vector2(150,36),26,"4FFF46")
    var go: TextureButton=_btn93(p,"idCardUpgrade","突 破",Vector2(320,740),_issue93)
    go.disabled=published93 or quote93.is_empty() or not request93.is_empty()
    if go.disabled and not published93: go.tooltip_text="当前私有验收仅允许指定空闲材料；请点击材料选择"
func _open_picker93() -> void:
    if published93 or not _fresh93() or not request93.is_empty() or is_instance_valid(picker93): return
    picker93=_node93(self,"NativePage_EvolveMaterials_93C2",Vector2(0,186),Vector2(640,H));picker93.mouse_filter=Control.MOUSE_FILTER_STOP;picker93.z_index=10
    _win93(picker93,"选择材料")
    _button(picker93,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),_close_picker93)
    panel93.hide()
    var view:=ScrollContainer.new();view.name="idView";view.position=Vector2(0,30);view.size=Vector2(640,H-55);view.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;view.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER;picker93.add_child(view)
    var list:=VBoxContainer.new();list.name="idChildView";list.add_theme_constant_override("separation",0);list.custom_minimum_size=Vector2(640,0);view.add_child(list)
    # reuse the source list row renderer, with single-tap selection rather than EatCard confirmation.
    var saved: VBoxContainer=_list;_list=list
    for iid in candidates93:
        var r: Dictionary=_row93(int(iid));var a: Dictionary=owner93.call("attributes",int(iid))
        super._cell({"instance_id":iid,"card_id":int(r["m_card_id"]),"level":int(r["m_level"]),"config":material_cfg93,"attributes":a,"m_NowHp":r["m_NowHp"],"m_protected":r["m_protected"]})
        var n: Control=list.get_node("CardInstance_"+str(iid)) as Control
        for key in ["idLianGong","idChuanDai"]:
            var child: Node=n.get_node_or_null(key)
            if child!=null: n.remove_child(child);child.queue_free()
        var form_id: int=_form93(int(iid))
        if form_id>=0:
            var used: TextureRect=_sprite(n,"idUsed","UIPlay/CardList/used.png",Vector2(602,23));used.position.x=602-used.size.x
            if form_id in [8,9]:
                var support: TextureRect=_sprite(n,"idZhiYuanState","UIPlay/FormMain/zhiyuan.png",Vector2(145,95));support.position.x=145-support.size.x
        if r["m_protected"]:
            var lock_icon: TextureRect=_sprite(n,"idProtected","UIPlay/CardList/protected.png",Vector2(526,23));lock_icon.position.x=526-lock_icon.size.x
        var box: TextureRect=_sprite(n,"idCheckBox","UIPlay/CardList/check-k.png",Vector2(550,78));var tick: TextureRect=_sprite(box,"idCheckBoxSelect","UIPlay/CardList/check.png",box.size*0.5);tick.visible=int(iid)==selected93
        var tap:=Button.new();tap.name="idRowTap";tap.flat=true;tap.size=Vector2(640,128);tap.focus_mode=Control.FOCUS_NONE
        for style in ["normal","hover","pressed","disabled","focus"]: tap.add_theme_stylebox_override(style,StyleBoxEmpty.new())
        n.add_child(tap);tap.pressed.connect(_pick93.bind(int(iid)))
    _list=saved
func _pick93(iid: int) -> void:
    if not _fresh93() or not iid in candidates93: return
    selected93=iid;_close_picker93();_render93()
func _close_picker93() -> void:
    if is_instance_valid(picker93): remove_child(picker93);picker93.queue_free();picker93=null
    if is_instance_valid(panel93): panel93.show()
func _issue93() -> void:
    if not _fresh93() or quote93.is_empty() or not request93.is_empty(): return
    var actual: int=selected93 if selected93!=0 else int(candidates93[0])
    request93=owner93.call("growth93_d4_issue" if generic93 else "evolve93_issue",_packet93(actual),generation93,token93)
    if request93.is_empty(): return
    _render93();request_issued.emit(request93.duplicate(true))
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_O13_STAGE93C2_HOLD_TEST")!="1" and not request93.is_empty():
        var er: Dictionary=accept_evolve93(str(request93["ticket"]),1164,122,1,null)
        if not er.get("published",false):
            request93.clear();_render93()
func accept_evolve93(ticket: String,request_code: int,dest: int,response: int,body: Variant) -> Dictionary:
    if request93.is_empty() or request93.get("ticket")!=ticket: return {"ok":false}
    var r: Dictionary=owner93.call("growth93_d4_accept" if generic93 else "evolve93_accept",ticket,request_code,dest,response,body)
    if r.get("published",false):
        var h: Dictionary=_head93();generation93=int(h["generation"]);token93=str(h["token"]);state93=h["state"].duplicate(true);request93.clear();published93=true;selected93=0;candidates93.clear();_render93();_result93()
    elif response==2 and request_code==1164 and dest==122:
        request93.clear();_render93()
    return r
func _result93() -> void:
    result93=_node93(self,"UICardUpgradeResult",Vector2.ZERO,Vector2(640,1138));result93.z_index=30;result93.mouse_filter=Control.MOUSE_FILTER_STOP
    _nine93(result93,"idScreenCover","UIPlay/screencover.png",Vector2.ZERO,result93.size)
    var p: Control=_node93(result93,"idResultPanel",Vector2(51.5,369),Vector2(537,400))
    # Source XML has no explicit cap insets: Cocos Scale9Sprite default thirds.
    # Keep transparent side gutters in the fixed caps, not in the stretched center.
    var back: NinePatchRect=_nine93(p,"idBack","UIPlay/kb-scale.png",Vector2.ZERO,p.size)
    back.set_patch_margin(SIDE_LEFT,83);back.set_patch_margin(SIDE_RIGHT,83)
    back.set_patch_margin(SIDE_TOP,77);back.set_patch_margin(SIDE_BOTTOM,77)
    var decor: TextureRect=_sprite(p,"idDecor","UIPlay/kb-scale_zs.png",Vector2(268.5,393));decor.position.y=393-decor.size.y;_sprite(p,"idTitleBack","UIPlay/title-bk.png",Vector2(268.5,34));_sprite(p,"idEffect","UIPlay/CardUpgrade/halo.png",Vector2(268.5,-20));_sprite(p,"idTitleSprite","UIPlay/CardUpgrade/text-success.png",Vector2(268.5,0))
    for i in range(2):
        var cf: Dictionary=cfg93 if i==0 else newcfg93;var x: float=164+210*i
        var pic: TextureButton=_small93(p,"idCard" if i==0 else "idNewCard","Cards/head/"+str(cf["c_icon"])+".png",Vector2(x,95),func(): pass,str(cf["color"]) if generic93 else "orange");pic.disabled=true
        _l93(p,"idOldName" if i==0 else "idNewName",str(cf["name"]),Vector2(x-100,151),Vector2(200,30),20,_name_color93(cf),true)
    _sprite(p,"idArrow","UIPlay/CardUpgrade/arrow-result.png",Vector2(274,95))
    for i in range(3):
        var y: float=200+50*i;_sprite(p,"idResultIcon"+str(i),["UIPlay/card_hp.png","UIPlay/prop-att.png","UIPlay/card_def.png"][i],Vector2(119,y))
        _l93(p,"idResultOld"+str(i),str(attrs_old93[i]),Vector2(116.5,y-18),Vector2(125,36),24,"FFFBF0",true)
        _l93(p,"idResultNew"+str(i),str(attrs_new93[i]),Vector2(296.5,y-18),Vector2(125,36),24,"66FE6A",true)
        _sprite(p,"idResultArrow"+str(i),"UIPlay/CardUpgrade/arrow-result.png",Vector2(269,y),0.7)
    _btn93(p,"idGetPrize","确 定",Vector2(268.5,365),_dismiss_result93)
func _dismiss_result93() -> void:
    if is_instance_valid(result93): remove_child(result93);result93.queue_free();result93=null
func evolve_report93() -> Dictionary:
    return {"generation":generation93,"token":token93,"selected":selected93,"candidates":candidates93.duplicate(),"quote":quote93.duplicate(true),"request":request93.duplicate(true),"missing":_missing.duplicate(),"published":published93,"old":attrs_old93.duplicate(),"new":attrs_new93.duplicate()}
