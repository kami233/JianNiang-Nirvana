extends Control
# Original FabaoList wearing-mode projection. No live inventory or Session.
const ASSISTANTS=["xb","yb","tb"]
const FILTER_NAMES=["所有","舰炮","飞机","干扰弹","鱼雷","护盾","导弹"]
const FILTER_TYPES=["jp","fj","gr","yl","hd","dd"]
const COLORS={"white":"BDFFF1","green":"66FE0A","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A"}
var host: Control
var target_slot: int=-1
var target_iid: int=-1
var kind: String=""
var cells: Dictionary={}
var last_intent: Dictionary={}
var _closed: bool=false
var _assistant_props: Dictionary={}
var _report: Dictionary={}
# O3: existing certified child renderers, scoped to this candidate list.
const DetailPort=preload("res://scripts/original_brain/original_formal_fabaodesc_projection_stage73.gd")
const DetailView=preload("res://scripts/original_brain/original_formal_fabaodesc_view_stage73.gd")
const AssistantPort=preload("res://scripts/original_brain/original_formal_assistantdesc_projection_stage74.gd")
const AssistantView=preload("res://scripts/original_brain/original_formal_assistantdesc_view_stage74.gd")
const EnhanceView=preload("res://scripts/original_brain/original_formal_enhance_detail_stage78.gd")
const UpgradeView=preload("res://scripts/original_brain/original_formal_upgrade_detail_stage79.gd")
const AssistantUpgradeView=preload("res://scripts/original_brain/original_assistant_upgrade_view_stage79c.gd")
var _route_child: Control
var _route_stock_known: bool=false
var _route_money: int=-1
var _route_counts: Dictionary={}
var last_route: Dictionary={}


# JSON config IDs are numeric Variants. Canonical keys are decimal integer strings.
func _assistant_prop(cfg: Dictionary) -> Dictionary:
    var cid: int=int(cfg.get("id",0))
    var key: String=str(cid)
    var raw: Variant=_assistant_props.get(key,{})
    if not raw is Dictionary: return {}
    var prop: Dictionary=raw
    if cid<=0 or int(prop.get("id",0))!=cid or int(prop.get("enchant_prop_id1",0))!=int(cfg.get("enchant_prop_id1",-1)) or str(prop.get("element_type",""))!=str(cfg.get("element_type","")): return {}
    for field in ["prop_icon","prop_name","prop_num"]:
        if not prop.get(field) is String or str(prop.get(field,"")).is_empty(): return {}
    return prop

func _check_assistant_config(cfg: Dictionary) -> bool:
    var prop: Dictionary=_assistant_prop(cfg)
    print("A11O2AA_PROP_LOOKUP "+JSON.stringify({"raw_id":str(cfg.get("id","")),"id_type":typeof(cfg.get("id")),"canonical_key":str(int(cfg.get("id",0))),"found":not prop.is_empty(),"configs":_assistant_props.size(),"prop_id":int(cfg.get("enchant_prop_id1",0))}))
    return not prop.is_empty()

func pic(p: Control,id: String,path: String,at: Vector2,anchor: Vector2=Vector2(0.5,0.5),scale_factor: float=1.0) -> TextureRect:
    return host.call("_image",p,id,path,at,anchor,scale_factor) as TextureRect
func lab(p: Control,id: String,s: String,at: Vector2,px: int,col: String,anchor: Vector2=Vector2(0.5,0.5),font: String="UIFont/fzzy.ttf") -> Label:
    return host.call("_label",p,id,s,at,px,col,anchor,font) as Label
func node(p: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    return host.call("_node",p,id,xy,wh) as Control
func btn(p: Control,id: String,path: String,at: Vector2,wh: Vector2,action: Callable,disabled: bool=false) -> TextureButton:
    return host.call("_button",p,id,path,at,wh,action,disabled) as TextureButton
func configure(owner: Control,slot: int) -> bool:
    host=owner; target_slot=slot
    var r: Dictionary=host.call("_wearing_card")
    if r.is_empty() or not bool(host.get("_wearing_known")) or slot<0 or slot>=r["slots"].size(): return false
    target_iid=int(r["iid"]); kind=str(r["slots"][slot]["type"])
    var result: Dictionary=host.call("wearing_candidates_preview",slot,kind)
    if result["status"]!="DETACHED_ONLY": return false
    var data: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A11M2_ASSISTANT_UPGRADE_SOURCE.json"))
    if data is Dictionary and data.get("configs") is Dictionary: _assistant_props=data["configs"]
    if kind in ASSISTANTS:
        print("A11O2AA_PROP_DATA "+JSON.stringify({"parsed_dictionary":data is Dictionary,"configs":_assistant_props.size()}))
        if _assistant_props.size()!=186: return false
        var catalog: RefCounted=host.get("_catalog")
        for candidate in result["rows"]:
            if not _check_assistant_config(catalog.call("config","Fabaos",int(candidate["m_fabao_id"]))): return false
        var worn: Dictionary=r["gear"].get(slot,{})
        if not worn.is_empty() and not _check_assistant_config(worn["config"]): return false
    name="NativePage_WearingCandidates_A11O2A"; size=host.size; mouse_filter=Control.MOUSE_FILTER_STOP; z_index=2000
    # Existing formal list backdrop adapter (native GPlay background stack not yet certified).
    pic(self,"idBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2(0,size.y),Vector2(0,1))
    var h: float=size.y-316.0
    var panel: Control=node(self,"UIFabaoList",Vector2(0,233),Vector2(640,h))
    var mid:=NinePatchRect.new(); mid.name="idMidSprite"; mid.texture=host.call("_tex","UIPlay/beijing-mid.png") as Texture2D; mid.size=panel.size; mid.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: mid.set_patch_margin(side,45)
    panel.add_child(mid)
    pic(panel,"idTitleSprite","UIPlay/beijing-title.png",Vector2(320,-59),Vector2(0.5,0))
    pic(panel,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    lab(panel,"idMainTitle","穿 戴" if host.call("_wearing_main_mode") else "穿    戴",Vector2(325,-27),30,"FFFFFF",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    btn(panel,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),Callable(self,"close_page"))
    var current: Dictionary=r["gear"].get(slot,{})
    var occupied: bool=not current.is_empty()
    if occupied:
        var e: Dictionary={"m_fabao_id":int(current["config"]["id"]),"m_fabao_inst_id":int(current["instance_id"]),"m_level":int(current["level"]),"m_host":target_iid,"m_enchant_level":int(current["enchant"])}
        var header: Control=node(panel,"idLayer",Vector2(0,20),Vector2(640,128)); render_row(header,e,true)
    var assistant: bool=kind in ASSISTANTS
    var filter_bottom: float=190.0 if occupied else 65.0
    var bar: Control=node(panel,"idFilterNode",Vector2(24,filter_bottom-43),Vector2(590,43)); bar.clip_contents=true
    var title_view: Control=node(bar,"idTitleView2" if assistant else "idTitleView",Vector2(-5 if assistant else (-95 if kind=="dd" else 0),0),Vector2(580 if assistant else 665,43))
    var names: Array=["所有","攻击","抗性","耐久"] if assistant else FILTER_NAMES
    var prefix: String="UICellBack/" if assistant else "UIPlay/EquipList/"
    var step: float=145.0 if assistant else 95.0
    # getIndexByType() returns 1 for assistant types, so source highlights '所有'.
    var selected: int=0 if assistant else FILTER_TYPES.find(kind)+1
    for i in range(names.size()):
        var cell: Control=node(title_view,"FabaoClass_"+str(i),Vector2(i*step,0),Vector2(step,43))
        pic(cell,"idImage",prefix+("btn_fabaoleibie_sel.png" if i==selected else "btn_fabaoleibie_dis.png"),Vector2(step*0.5,21.5))
        lab(cell,"idFuncName",names[i],Vector2(step*0.5,21.5),24,"FFEABD" if i==selected else "AFAFAF")
    bar.set_meta("source_touch_enabled",false)
    bar.set_meta("source_arrows_visible",false)
    var scroll:=ScrollContainer.new(); scroll.name="idView"; scroll.position=Vector2(0,195 if occupied else 80); scroll.size=Vector2(640,h-(225 if occupied else 110)); scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER; scroll.clip_contents=true; panel.add_child(scroll)
    var list:=VBoxContainer.new(); list.name="idChildView2" if assistant else "idChildView"; list.add_theme_constant_override("separation",0); list.custom_minimum_size=Vector2(640,0); scroll.add_child(list)
    var ids: Array=[]
    for e in result["rows"]:
        var row:=Control.new(); row.name="Cell_"+str(e["m_fabao_inst_id"]); row.custom_minimum_size=Vector2(640,128); row.mouse_filter=Control.MOUSE_FILTER_IGNORE; list.add_child(row)
        render_row(row,e,false); cells[int(e["m_fabao_inst_id"])]=row; ids.append(int(e["m_fabao_inst_id"]))
    if ids.is_empty(): lab(panel,"idNothing","当前没有可进行此操作的装备",Vector2(320,h*0.5),30,"FF0000")
    # XML parent idBottom is hidden and wearing branch never enables it.
    var bottom: Control=node(panel,"idBottom",Vector2(0,h-15),Vector2(640,120)); bottom.hide()
    var strip: Control=node(bottom,"idFabaoEquip",Vector2(0,62),Vector2(640,110))
    var xs: Array=[62,165,268,372,474,578]
    for i in range(6):
        var slot_node: Control=node(strip,"idItem"+str(i+1),Vector2(xs[i]-55,-55),Vector2(110,110))
        slot_node.set_meta("source_tag",101+i); slot_node.set_meta("selected",i==slot); slot_node.set_meta("locked",i>=r["slots"].size() or int(r["level"])<int(r["slots"][i]["level_req"]))
    _report={"slot":slot,"card":target_iid,"kind":kind,"occupied":occupied,"assistant":assistant,"ids":ids,"filter_bottom":filter_bottom,"view_height":scroll.size.y,"filter_locked":true,"bottom_visible":false,"gameplay_authorized":false}
    print("A11O2A_LIST_REPORT "+JSON.stringify(_report))
    return true

func render_row(row: Control,e: Dictionary,current: bool,research: bool=false) -> void:
    var catalog: RefCounted=host.get("_catalog")
    var cfg: Dictionary=catalog.call("config","Fabaos",int(e["m_fabao_id"]))
    var c: String=str(cfg["color"]); var type: String=str(cfg["element_type"]); var assistant: bool=type in ASSISTANTS
    var iid: int=int(e["m_fabao_inst_id"]); var lv: int=int(e["m_level"])
    pic(row,"idBack","UICellBack/cellBack_Style1_nor.png",Vector2(320,64))
    var icon: Control=node(row,"idSprite",Vector2(37,8),Vector2(110,110))
    pic(icon,"idBack","UIPlay/110x110card.png",Vector2(55,55))
    pic(icon,"idGround","UIPlay/bj-"+c+".png",Vector2(55,55))
    pic(icon,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    var en: int=int(e.get("m_enchant_level",-1))
    if not assistant and en>=0:
        var strip: TextureRect=pic(icon,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2(5,80),Vector2(0,1))
        for j in range(mini(en,6)): pic(strip,"idKaiFaLevel"+str(j+1),"UIIcon/kf_level_star.png",Vector2(0,strip.size.y-12*j),Vector2(0,1))
    pic(icon,"idColor","UIIcon/iconKuang/equie-"+c+".png",Vector2(55,55))
    pic(icon,"idType","UIIcon/EquipType/elem-"+type+".png",Vector2(107,3),Vector2(1,0))
    if not assistant: lab(icon,"idLevel",str(lv),Vector2(18,96),20,"FFFFFF",Vector2(0.5,0.5),"UIFont/a11g2/20fangzheng.fnt")
    var gz: int=int(floor(float(int(cfg["id"])%1000)/100.0))
    if gz>0: lab(icon,"idGaiZaoLevel","+"+str(gz),Vector2(105,96),20,"FFFFFF",Vector2(1,0.5),"UIFont/a11g2/20fangzheng.fnt")
    lab(row,"idName",str(cfg["name"]),Vector2(160,23),25,str(COLORS.get(c,"BDFFF1")),Vector2(0,0.5))
    var hid: int=int(e["m_host"])
    if hid>0:
        var hn: String=str(e.get("host_name","?")); var hc: String=str(COLORS.get(str(e.get("host_color","")),"FFEABD"))
        for card in host.get("_cards"):
            if int(card["iid"])==hid: hn=str(card["config"]["name"]); hc=str(COLORS.get(str(card["config"]["color"]),"BDFFF1")); break
        lab(row,"idHost",hn,Vector2(600,23),25,hc,Vector2(1,0.5))
    if assistant:
        var p: Dictionary=_assistant_prop(cfg)
        if not p.is_empty():
            var tex: TextureRect=pic(row,"idEncSprite","UIIcon/Enchant/"+str(p["prop_icon"]),Vector2(168,73))
            var lbl: Label=lab(tex,"idEncName",str(p["prop_name"]),Vector2(40,tex.size.y-8),20,"FFFFFF",Vector2(0,1))
            lab(lbl,"idEncNum",str(p["prop_num"]),Vector2(79,lbl.size.y),20,"66FE0A",Vector2(0,1))
        else: push_error("A11O2AA_CHECK_FAIL ASSISTANT_PROPERTY_PRECHECK_BYPASSED")
    else:
        var power: Dictionary=catalog.call("base_fabao",int(cfg["id"]),lv)
        pic(row,"idPowerIcon","UIPlay/prop-hp.png",Vector2(165,68),Vector2(0.5,0.5),0.9375)
        lab(row,"idPower",str(power.get("power","?")),Vector2(185,83),25,"F0FFFC",Vector2(0,1))
        var rc: String=str(cfg.get("range","")); var rn: String=str({"single":"单体","single2":"后排单体","vert":"竖排","horz":"横排","horz1":"前排","horz2":"后排"}.get(rc,"")); var ri: String=str({"single":"dt","single2":"dt","vert":"sp","horz":"hp","horz1":"hp","horz2":"hp"}.get(rc,""))
        if rc=="rand":
            var num: int=int(cfg.get("num",0)); rn="全体" if num>=5 else ("随机单体" if num==1 else ("随机%d个"%num if num>=2 else "随机")); ri="qt" if num>=5 else "sj"
        if not ri.is_empty(): pic(row,"idSkill","UIIcon/SkillType/skill-"+ri+".png",Vector2(165,98),Vector2(0.5,0.5),0.9375)
        lab(row,"idSkillRange",rn,Vector2(185,113),20,"FFCD93",Vector2(0,1))
        var sk: String=str(cfg.get("skill","")); var st: String=str({"attack":"伤害","shield":"吸收伤害","stun":"定身","silence":"沉默","break":"破盾"}.get(sk,""))
        if not st.is_empty():
            pic(row,"idSkillMsgIcon","UIIcon/SkillType/skill-"+sk+".png",Vector2(278,98),Vector2(0.5,0.5),0.9375)
            lab(row,"idSkillMsg",st,Vector2(293,113),20,"FFCD93",Vector2(0,1))
    if not current and not research:
        var equip: TextureButton=btn(row,"idItemPutUpBtn","UIPlay/btn-3-nor.png",Vector2(548,84),Vector2(105,38),Callable(self,"choose").bind(iid))
        equip.texture_pressed=host.call("_tex","UIPlay/btn-3-sel.png") as Texture2D
        lab(equip,"idText","穿 戴",Vector2(52.5,19),25,"FFFFFF",Vector2(0.5,0.5),"UIFont/25haohan.fnt")
    if current:
        var card: Dictionary=host.call("_wearing_card")
        if not card.is_empty():
            for sp in card["desc"].get("spFabaoList",{}).values():
                if sp is Dictionary and int(sp.get("id",-1))==int(cfg["id"]):
                    var only: TextureRect=pic(row,"idOnly","UIPlay/onlyIcon.png",Vector2(90,103))
                    var glow: TextureRect=pic(only,"idOnlyBG","UIPlay/onlyBG.png",only.size*0.5)
                    var t:=only.create_tween().set_loops(); var yy: float=only.position.y; t.tween_property(only,"position:y",yy-10,0.5); t.tween_property(only,"position:y",yy,0.5)
                    var g:=glow.create_tween().set_loops(); g.tween_property(glow,"modulate:a",0.0,0.5); g.tween_property(glow,"modulate:a",1.0,0.5)
                    break
        if not assistant and lv<int(cfg.get("lvlimit",0)):
            var enhance: TextureButton=btn(row,"idLianGong","UIPlay/btn-3-nor.png",Vector2(438,84),Vector2(105,38),Callable(self,"open_internal_route").bind("ENHANCE",iid))
            lab(enhance,"idText","强 化",Vector2(52.5,19),25,"FFFFFF",Vector2(0.5,0.5),"UIFont/25haohan.fnt")
        if int(cfg.get("upgrade_id",0))>0:
            var upgrade: TextureButton=btn(row,"idFuMo","UIPlay/btn-3-nor.png",Vector2(548,84),Vector2(105,38),Callable(self,"open_internal_route").bind("UPGRADE",iid))
            lab(upgrade,"idText","改 造",Vector2(52.5,19),25,"FFFFFF",Vector2(0.5,0.5),"UIFont/25haohan.fnt")
    # Original UIFabaoBase_OnTap dispatches normal instance / assistant config detail.
    if not research:
        var hit:=Button.new(); hit.name="idDetailTap"; hit.flat=true; hit.size=Vector2(110,110); hit.focus_mode=Control.FOCUS_NONE
        icon.add_child(hit); hit.pressed.connect(Callable(self,"open_internal_route").bind("DETAIL",iid))
    row.set_meta("instance_id",iid); row.set_meta("current",current)

func choose(iid: int) -> void:
    if _closed or is_instance_valid(_route_child) or not cells.has(iid): return
    var r: Dictionary=host.call("_wearing_card")
    if r.is_empty() or int(r["iid"])!=target_iid: return
    last_intent=host.call("wearing_equip_preview",target_slot,iid,kind)
    print("A11O2A_EQUIP_INTENT "+JSON.stringify(last_intent))
    if host.has_method("_o8b_candidate_intent"): host.call("_o8b_candidate_intent",self,last_intent)

func report() -> Dictionary:
    return _report.duplicate(true)
func close_page() -> void:
    if _closed: return
    if is_instance_valid(_route_child):
        close_internal_route(); return
    _closed=true; host.call("_close_wearing_candidates",self)

# Detached resource witness only: an explicitly complete stock map; absent key is zero
# ONLY under that witness. Never read/write actual player stock from this route.
func bind_internal_stock_fixture(money: int,counts: Dictionary) -> bool:
    if _closed or is_instance_valid(_route_child): return false
    _route_money=-1; _route_counts={}; _route_stock_known=false
    if money<0: return false
    for key in counts:
        if not key is String or not str(key).is_valid_int() or int(key)<=0 or str(int(key))!=key: return false
        if not counts[key] is int or int(counts[key])<0: return false
    _route_money=money; _route_counts=counts.duplicate(true); _route_stock_known=true
    return true

func _route_row(e: Dictionary) -> Dictionary:
    var iid: int=int(e.get("m_fabao_inst_id",0)); var fid: int=int(e.get("m_fabao_id",0)); var lv: int=int(e.get("m_level",0)); var owner_id: int=int(e.get("m_host",0))
    var catalog: RefCounted=host.get("_catalog")
    var cfg: Dictionary=catalog.call("config","Fabaos",fid)
    if iid<=0 or cfg.is_empty(): return {}
    var fb: Dictionary=e.duplicate(true)
    fb["power"]=catalog.call("base_fabao",fid,lv).get("power",0)
    # This is a detached base-config projection, not live FillInfo power.
    # Only the known equipped witness can supply a development level.
    for card in host.get("_cards"):
        if int(card["iid"])!=owner_id: continue
        var gear: Dictionary=card["gear"].get(int(e.get("m_slot",-1)),{})
        if int(gear.get("instance_id",0))==iid: fb["m_enchant_level"]=int(gear["enchant"])
    var loc: Dictionary={"where":"BAG" if owner_id==0 else "EQUIPPED","card":owner_id,"slot":int(e.get("m_slot",-1))}
    return {"instance_id":iid,"config":cfg,"fabao":fb,"location":loc}

func _route_reject(reason: String) -> bool:
    last_route["reason"]=reason
    print("A11O3_ROUTE "+JSON.stringify(last_route))
    return false

func open_internal_route(action: String,iid: int) -> bool:
    if _closed or is_instance_valid(_route_child): return false
    last_route={"ok":false,"action":action,"instance_id":iid,"slot":target_slot,"scope":"DETACHED_BASE_CONFIG_ONLY","gameplay_authorized":false}
    if not is_instance_valid(host) or not bool(host.get("_wearing_known")): return _route_reject("INVENTORY_UNKNOWN")
    var card: Dictionary=host.call("_wearing_card")
    if int(card.get("iid",-1))!=target_iid: return _route_reject("STALE_HOST")
    var current: bool=int(card.get("gear",{}).get(target_slot,{}).get("instance_id",0))==iid
    if not current and not cells.has(iid): return _route_reject("NOT_VISIBLE_INSTANCE")
    if action!="DETAIL" and not current: return _route_reject("CURRENT_HEADER_ONLY")
    var inv: Array=[]; var row: Dictionary={}
    for e in host.get("_wearing_rows"):
        var r: Dictionary=_route_row(e)
        if r.is_empty(): return _route_reject("INVALID_WITNESS")
        inv.append(r)
        if int(r["instance_id"])==iid: row=r
    if row.is_empty(): return _route_reject("INSTANCE_MISSING")
    if action in ["ENHANCE","UPGRADE"] and _gdba_ready():
        var state: Dictionary=host.get("_o7c_state")
        inv=state["rows"].duplicate(true)
        row={}
        for raw in inv:
            if int(raw.get("instance_id",0))==iid: row=raw; break
        if row.is_empty(): return _route_reject("JOURNAL_INSTANCE_MISSING")
    var fb: Dictionary=row["fabao"]; var cfg: Dictionary=row["config"]
    var fid: int=int(fb["m_fabao_id"]); var lv: int=int(fb["m_level"]); var level: int=int(host.get("_level")); var assistant: bool=str(cfg["element_type"]) in ASSISTANTS
    last_route["config_id"]=fid; last_route["assistant"]=assistant
    var view: Control; var args: Array=[]
    match action:
        "DETAIL":
            if level<6: return _route_reject("6级开启")
            if assistant:
                var assistant_data: Dictionary=AssistantPort.new().call("project_config",fid)
                if not assistant_data.get("ok",false): return _route_reject("DETAIL_SOURCE_UNAVAILABLE")
                view=AssistantView.new(); args=[assistant_data]
            else:
                if not fb.has("m_enchant_level"): return _route_reject("INSTANCE_ENCHANT_UNKNOWN")
                var overrides: Dictionary={}
                var state: Dictionary=host.get("_o7c_state")
                if not state.is_empty():
                    for i in range(1,4):
                        var key: String="enchant_prop_id%d"%i
                        if not fb.has("m_"+key): return _route_reject("INSTANCE_ENCHANT_PROP_UNKNOWN")
                        overrides[key]=fb["m_"+key]
                var d: Dictionary=DetailPort.new().call("project_config",fid,lv,int(fb["m_enchant_level"]),overrides)
                if not d.get("ok",false): return _route_reject(str(d.get("reason","DETAIL_SOURCE_BLOCKED")))
                d["mode"]="DETACHED_INSTANCE_BASE_PREVIEW"; d["instance_id"]=iid; d["location"]=row["location"].duplicate(true)
                view=DetailView.new(); args=[d]
        "ENHANCE":
            if assistant or lv>=int(cfg.get("lvlimit",0)): return _route_reject("ENHANCE_UNAVAILABLE")
            view=EnhanceView.new(); args=[row,level,_route_money]
        "UPGRADE":
            if level<12: return _route_reject("装备改造12级开启!")
            if int(cfg.get("upgrade_id",0))<=0: return _route_reject("NO_SOURCE_UPGRADE")
            if not _route_stock_known: return _route_reject("MATERIAL_STOCK_UNKNOWN")
            view=AssistantUpgradeView.new() if assistant else UpgradeView.new(); args=[row,inv,_route_counts.duplicate(true),level,_route_money]
        _: return _route_reject("UNKNOWN_ROUTE")
    add_child(view)
    if not bool(view.callv("configure",args)):
        remove_child(view); view.queue_free(); return _route_reject("SOURCE_VIEW_BLOCKED")
    if action=="DETAIL" and not assistant:
        var state: Dictionary=host.get("_o7c_state")
        if not state.is_empty(): view.call("bind_link_inventory_fixture",state["rows"],state["counts"],true,int(state["money"]),int(state["level"]))
    _route_child=view; view.connect("close_requested",Callable(self,"close_internal_route"))
    if _gdba_ready() and current:
        if action=="ENHANCE" and view.get_script()==EnhanceView:
            view.connect("o8c_request_intent",Callable(self,"_gdba_enhance_intent").bind(view))
        elif action=="UPGRADE" and view.get_script()==UpgradeView and (_gdba_upgrade_allowed(row,view.get("projection")) or _gdbc_cross_allowed(row,view.get("projection"))):
            view.set("_o8f_enabled",true)
            view.connect("o8f_make_intent",Callable(self,"_gdba_upgrade_intent").bind(view))
        elif action=="UPGRADE" and view.get_script()==AssistantUpgradeView and _gdbb_assistant_allowed(row,view.get("projection")):
            view.set("_o8f_enabled",true)
            view.connect("o8f_make_intent",Callable(self,"_gdba_upgrade_intent").bind(view))
    get_node("UIFabaoList").hide()
    last_route["ok"]=true; last_route["reason"]="SOURCE_CHILD_READONLY"; last_route["page"]=str(view.name)
    print("A11O3_ROUTE "+JSON.stringify(last_route)); return true

func close_internal_route() -> void:
    if not is_instance_valid(_route_child): return
    var v: Control=_route_child; _route_child=null
    _gdba_cancel_owned()
    v.hide(); remove_child(v); v.queue_free()
    if not _closed: get_node("UIFabaoList").show()

# O8GDBA: retain exact source header controls. Explicit session only.
const GDBAReplay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const GDBASelection=preload("res://scripts/original_brain/original_upgrade_material_selection_stage79d.gd")
var _gdba_dispatch: Dictionary={}
var _gdba_ticket: String=""
func _gdba_ready() -> bool:
    if _closed or not is_instance_valid(host): return false
    var owner: Node=host.get_parent()
    return is_instance_valid(owner) and owner.has_method("_gdba_session_ready") and bool(owner.call("_gdba_session_ready",host,self))
func _gdba_current_row() -> Dictionary:
    if not _gdba_ready(): return {}
    var card: Dictionary=host.call("_wearing_card")
    if int(card.get("iid",0))!=target_iid: return {}
    var iid: int=int(card.get("gear",{}).get(target_slot,{}).get("instance_id",0))
    if iid<=0: return {}
    var state: Dictionary=host.get("_o7c_state")
    for row in state.get("rows",[]):
        if int(row.get("instance_id",0))!=iid: continue
        var loc: Dictionary=row.get("location",{})
        if loc.get("where")=="EQUIPPED" and int(loc.get("card",0))==target_iid and int(loc.get("slot",-1))==target_slot: return row
    return {}
func _gdba_upgrade_allowed(row: Dictionary,proj: Dictionary) -> bool:
    if row.is_empty() or not proj.get("ok",false) or proj.get("assistant",false) or proj.get("multi_material",false): return false
    var rid: int=int(proj.get("edge",{}).get("recipe_id",0))
    var spec: Dictionary=GDBAReplay.MAKE_RECIPES.get(rid,{})
    return not spec.is_empty() and spec["upgrade"] and int(spec["material_count"])==2 and int(spec["material_cfg"])==int(row["fabao"]["m_fabao_id"]) and spec["items"].is_empty()
func _gdba_enhance_intent(intent: Dictionary,child: Control) -> void:
    _gdba_submit(child,intent)
func _gdba_upgrade_intent(child: Control) -> void:
    _gdba_submit(child,{"code":1059})
func _gdba_submit(child: Control,intent: Dictionary) -> void:
    if not _gdba_ready() or not _gdba_dispatch.is_empty(): return
    _gdba_dispatch=intent.duplicate(true)
    var result: Dictionary=host.get_parent().call("_gdba_begin_internal",host,self,child)
    _gdba_dispatch={}
    if result.get("ok",false): _gdba_ticket=str(result["ticket"])
func _gdba_cancel_owned() -> void:
    if _gdba_ready(): host.get_parent().call("_gdba_cancel_internal",host,self,_gdba_ticket)
    _gdba_ticket=""
func _gdba_operation(child: Control) -> Dictionary:
    if _gdba_dispatch.is_empty() or not _gdba_ready() or not is_instance_valid(child) or child!=_route_child or child.get_parent()!=self or child.is_queued_for_deletion() or not child.is_visible_in_tree(): return {}
    var row: Dictionary=_gdba_current_row()
    if row.is_empty(): return {}
    var iid: int=int(row["instance_id"])
    var state: Dictionary=host.get("_o7c_state")
    if _gdba_dispatch.get("code")==1058 and child.get_script()==EnhanceView:
        if _gdba_dispatch.get("dest")!=122 or _gdba_dispatch.get("sent",true) or _gdba_dispatch.get("gameplay_authorized",true) or child.get("fb")!=row["fabao"]: return {}
        var p: Dictionary=_gdba_dispatch.get("packet",{})
        if p.size()!=4 or p.get("m_fabao_inst_id")!=iid or p.get("m_card_inst_id")!=target_iid or p.get("m_from_card")!=true or typeof(p.get("m_IsAuto"))!=TYPE_BOOL: return {}
        var current: Dictionary=child.get("port").call("project",row,int(state["level"]),int(state["money"]))
        if current!=child.get("projection"): return {}
        var expected: Dictionary=child.get("port").call("request",current,p["m_IsAuto"])
        for key in p:
            if expected.get(key)!=p[key]: return {}
        return {"code":1058,"packet":p.duplicate(true)}
    if _gdba_dispatch.get("code")==1059 and child.get_script()==AssistantUpgradeView:
        return _gdbb_assistant_operation(child,row,state)
    if _gdba_dispatch.get("code")!=1059 or child.get_script()!=UpgradeView or not child.get("_o8f_enabled") or not child.get("_o8f_dispatching") or child.call("_m3_busy"): return {}
    var proj: Dictionary=child.get("projection")
    var cross: bool=_gdbc_cross_allowed(row,proj)
    if not cross and not _gdba_upgrade_allowed(row,proj): return {}
    var recomputed: Dictionary=child.get("port").call("project",row,state["rows"],state["counts"],int(state["level"]),int(state["money"]))
    if proj!=recomputed: return {}
    var plan: Dictionary=GDBASelection.resolve(proj,child.get("_m3_selected"))
    if not plan.get("ok",false) or plan.get("gate")!="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" or plan.get("fabao_ids",[]).size()!=(1 if cross else 2) or int(plan["fabao_ids"].back())!=iid: return {}
    if cross:
        if not child.get("_m3_selected").is_empty(): return {}
        return {"code":1059,"packet":{"m_recipe_id":int(proj["edge"]["recipe_id"]),"m_card_inst_id":[],"m_fabao_inst_id":[iid],"m_equipFabao_SlotIdx":target_slot,"m_fabao_to_card_inst_id":target_iid}}
    var material: int=int(plan["fabao_ids"][0])
    var bag: bool=false
    for r in state["rows"]:
        if int(r["instance_id"])==material and r["location"].get("where")=="BAG": bag=true; break
    if not bag: return {}
    return {"code":1059,"packet":{"m_recipe_id":int(proj["edge"]["recipe_id"]),"m_card_inst_id":[],"m_fabao_inst_id":plan["fabao_ids"].duplicate(),"m_equipFabao_SlotIdx":target_slot,"m_fabao_to_card_inst_id":target_iid}}

# O8GDBB: same assistant policy as the independently certified assistant page.
func _gdbb_assistant_allowed(row: Dictionary,p: Dictionary) -> bool:
    if not p.get("ok",false) or not p.get("assistant",false) or int(p.get("instance_id",0))!=int(row.get("instance_id",-1)) or int(row.get("instance_id",0))<=0: return false
    var fb: Dictionary=row.get("fabao",{})
    var edge: Dictionary=p.get("edge",{})
    var spec: Dictionary=GDBAReplay.ASSISTANT_MAKE_RECIPES.get(int(edge.get("recipe_id",0)),{})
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
func _gdbb_assistant_operation(child: Control,row: Dictionary,state: Dictionary) -> Dictionary:
    if not child.get("_o8f_enabled") or not child.get("_o8f_dispatching") or child.call("_m3_busy"): return {}
    var p: Dictionary=child.get("projection")
    if not _gdbb_assistant_allowed(row,p): return {}
    var current: Dictionary=child.get("port").call("project",row,state["rows"],state["counts"],int(state["level"]),int(state["money"]))
    if current!=p or not child.get("_m3_selected").is_empty(): return {}
    var plan: Dictionary=GDBASelection.resolve(current,[])
    var gate: String=str(plan.get("gate",""))
    var confirmed: bool=bool(child.get("_o8gdaa_confirming"))
    if not plan.get("ok",false) or (gate!="EQUIPPED_MATERIAL_CONFIRMATION_PENDING" if confirmed else gate!="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"): return {}
    var expected: Dictionary=plan.duplicate(true)
    if confirmed: expected["confirmed"]=true
    if child.get("_m3_last_request")!=expected: return {}
    var ids: Array=plan.get("fabao_ids",[])
    var rid: int=int(p["edge"]["recipe_id"])
    var spec: Dictionary=GDBAReplay.ASSISTANT_MAKE_RECIPES[rid]
    if ids.size()!=int(spec["material_count"]) or ids.is_empty() or int(ids.back())!=int(row["instance_id"]): return {}
    return {"code":1059,"packet":{"m_recipe_id":rid,"m_card_inst_id":[],"m_fabao_inst_id":ids.duplicate(),"m_equipFabao_SlotIdx":target_slot,"m_fabao_to_card_inst_id":target_iid}}

# GDBC: existing equipped primary, no manual secondary material.
func _gdbc_cross_allowed(row: Dictionary,proj: Dictionary) -> bool:
    if not proj.get("ok",false) or not proj.get("multi_material",false) or proj.get("assistant",false): return false
    var e: Dictionary=proj.get("edge",{})
    var rid: int=int(e.get("recipe_id",0))
    var spec: Dictionary=GDBAReplay.MAKE_RECIPES.get(rid,{})
    if spec.is_empty() or spec["upgrade"] or int(spec["material_count"])!=1: return false
    var fb: Dictionary=row.get("fabao",{})
    var loc: Dictionary=row.get("location",{})
    if loc.get("where","")!="EQUIPPED" or int(loc.get("card",0))!=target_iid or int(loc.get("slot",-1))!=target_slot or int(row.get("instance_id",0))!=int(proj.get("instance_id",-1)) or int(row.get("instance_id",0))<=0: return false
    if int(fb.get("m_fabao_id",0))!=int(spec["material_cfg"]) or int(fb.get("m_level",0))<int(spec["material_level"]): return false
    if int(e.get("target_id",0))!=int(spec["target"]) or int(e.get("money",-1))!=int(spec["money"]) or int(proj.get("cost",-1))!=int(spec["money"]): return false
    var cfg: Dictionary=row.get("config",{})
    if int(cfg.get("id",0))!=int(spec["material_cfg"]) or int(cfg.get("upgrade_id",0))!=int(spec["target"]) or str(cfg.get("element_type",""))!=kind or spec["items"].is_empty(): return false
    var items: Dictionary={}
    for m in proj.get("materials",[]):
        var key: int=int(m.get("item_id",0))
        if int(m.get("type",-1))!=2 or key<=0 or items.has(key): return false
        items[key]=int(m.get("num",0))
    return items==spec["items"]
