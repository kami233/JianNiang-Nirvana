extends "res://scripts/original_brain/original_formal_formmain_stage81b.gd"
# Source SCForm.GetCardInstTabInTwoForm: compact main, pad to five, append support.
var _display: Dictionary={}
var _bound: Dictionary={}
var _damage: Dictionary={}
var _account: RefCounted
var _confirm_token: String=""
var _confirm_generation: int=0
var _confirm_iid: int=0
var _receipt: Dictionary={}
func bind_a10d_account(account: RefCounted) -> bool:
    if OS.get_environment("JN_O11A10D_EXPLICIT_TEST")!="1" or _account!=null or account==null or account.get_script()!=preload("res://scripts/original_brain/original_a10d_ui_account_stage91a10d.gd"): return false
    _account=account
    return _refresh_account(-1)
func _refresh_account(selected: int) -> bool:
    var v: Dictionary=_account.call("account_view")
    if v.is_empty() or int(v["generation"])<39 or v["real_player_bound"] or v["master_blocked"]!=14: return false
    var state: Dictionary=v["state"]
    if state["forms"].size()!=2 or state["forms"][0]["m_slots"].size()>5 or state["forms"][1]["m_slots"].size()>6: return false
    var rows: Array=[];var attrs: Array=[];var ids: Array=[];var display: Dictionary={}
    var damage: Dictionary={}
    for j in range(2):
        var f: Dictionary=state["forms"][j]
        if int(f["m_form_idx"])!=j*8: return false
        for slot in f["m_slots"]:
            var iid: int=int(slot["m_card_inst_id"]);var raw: Dictionary={}
            for c in state["cards"]:
                if int(c["m_card_inst_id"])==iid: raw=c
            if raw.is_empty() or iid in ids: return false
            var st: Dictionary=_account.call("attributes",iid)
            if not st.get("ok",false): return false
            var gear: Dictionary={}
            for item in raw["m_slots"]:
                var g: Dictionary=item["m_fabao"]
                gear[int(item["m_slot_idx"]) ]={"id":int(g["m_fabao_id"]),"instance_id":int(g["m_fabao_inst_id"]),"level":int(g["m_level"]),"enchant":int(g["m_enchant_level"])}
            display[(0 if j==0 else 5)+f["m_slots"].find(slot)]=rows.size()
            rows.append({"instance_id":iid,"card_id":int(raw["m_card_id"]),"level":int(raw["m_level"]),"gear":gear})
            attrs.append(st);ids.append(iid);damage[iid]=int(raw["m_NowDamagedState"])
    if ids.is_empty(): return false
    _display=display;_damage=damage;_bound={"generation":int(v["generation"]),"token":v["token"]}
    if not super.bind_fixture(rows,int(state["packet_context"]["m_level"])): return false
    for i in range(_cards.size()): _cards[i]["stats"]=attrs[i]
    _selected=0 if selected<0 else ids.find(selected)
    if _selected<0: return false
    if not _project_inventory(state): return false
    _rebuild()
    var queue_btn: BaseButton=_panel.find_child("idListBtn",true,false) as BaseButton
    if is_instance_valid(queue_btn): queue_btn.disabled=true
    return _missing.is_empty()
func _can_unload() -> bool:
    if not _can_equip() or _wearing_card().get("gear",{}).is_empty(): return false
    return _preview_intent(wearing_unequip_all_preview(true))
func _can_equip() -> bool:
    if _account==null or int(_bound.get("generation",0))<39 or _selected<0 or _selected>=_cards.size(): return false
    var v: Dictionary=_account.call("account_view")
    return not v.is_empty() and v["token"]==_bound["token"] and int(v["generation"])==int(_bound["generation"])
func _preview_intent(intent: Dictionary) -> bool:
    if not _can_equip() or intent.get("status")!="PREVIEW_ONLY" or intent.get("dest")!=122 or intent.get("gameplay_authorized",true) or intent.get("session_started",true): return false
    var code: int=int(intent.get("code",0));var body: Dictionary=intent.get("packet",{})
    if code not in [1056,1077] or int(body.get("m_card_inst_id",0))!=int(_wearing_card().get("iid",-1)): return false
    return _account.call("preview_ui",code,body,int(_bound["generation"]),str(_bound["token"])).get("ok",false)
func candidate_allowed(slot: int,iid: int,kind: Variant) -> bool:
    return _preview_intent(wearing_equip_preview(slot,iid,kind))
func _project_inventory(state: Dictionary) -> bool:
    var result: Array=[];var seen: Array=[]
    var entries: Array=[];var hosts: Dictionary={}
    for g in state["bag"]: entries.append({"g":g,"host":0,"slot":-1})
    for c in state["cards"]:
        hosts[int(c["m_card_inst_id"])]=_catalog.call("config","Cards",int(c["m_card_id"]))
        for sl in c["m_slots"]: entries.append({"g":sl["m_fabao"],"host":int(c["m_card_inst_id"]),"slot":int(sl["m_slot_idx"])})
    for entry in entries:
        var g: Dictionary=entry["g"]
        var iid: int=int(g["m_fabao_inst_id"]);var fid: int=int(g["m_fabao_id"]);var lv: int=int(g["m_level"])
        var cfg: Dictionary=_catalog.call("config","Fabaos",fid)
        if iid<=0 or iid in seen or cfg.is_empty() or lv<1 or lv>int(cfg.get("lvlimit",0)): return false
        seen.append(iid);result.append({"m_fabao_id":fid,"m_fabao_inst_id":iid,"m_level":lv,"m_host":entry["host"],"m_slot":entry["slot"],"m_enchant_level":int(g["m_enchant_level"]),"color":str(cfg["color"]),"element_type":str(cfg["element_type"]),"skill":str(cfg.get("skill",""))})
    if seen.size()!=entries.size(): return false
    for e in result:
        var h: Dictionary=hosts.get(int(e["m_host"]),{})
        if not h.is_empty():
            e["host_name"]=str(h["name"]);e["host_color"]=str(h["color"])
    _wearing_rows=result;return true
func _select(index: int) -> void:
    if is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal): return
    super._select(index)
# Forward actual viewport input to the certified Stage81B mouse adapter.
func _input(event: InputEvent) -> void:
    super._input(event)

func bind_fixture(_rows: Array,_player_level: int) -> bool: return false
func bind_wearing_inventory_fixture(_rows: Array) -> bool: return false
func _wearing_slot_hit(cell: Control,i: int) -> void:
    if _can_equip(): super._wearing_slot_hit(cell,i)
func _open_wearing_candidates(slot: int) -> bool:
    if not _can_equip() or is_instance_valid(_wearing_page) or is_instance_valid(_unload_modal) or not _panel.is_visible_in_tree() or wearing_route_preview(slot)!="WEARING_LIST": return false
    var v: Control=preload("res://scripts/original_brain/original_a10c_wearing_list_stage91a10c.gd").new()
    add_child(v)
    if not v.call("configure",self,slot):
        remove_child(v);v.queue_free();return false
    v.set_meta("a10c_token",_bound["token"]);v.set_meta("a10c_generation",int(_bound["generation"]))
    _wearing_page=v;_wearing_panel_was_visible=_panel.visible;_panel.hide();return true
func _open_queue() -> void: return
var _drag_binding: Dictionary={}
func _gesture_available() -> bool:
    return _can_equip() and super._gesture_available()
func _gesture_start(slot: int,point: Vector2) -> void:
    super._gesture_start(slot,point)
    _drag_binding={"token":_bound["token"],"generation":_bound["generation"],"iid":int(_wearing_card()["iid"]),"source":slot}
func _gesture_cleanup() -> void:
    super._gesture_cleanup()
    _drag_binding={}
func _gesture_end(point: Vector2) -> void:
    var src: int=_drag_source;var dst: int=_gesture_hit(point);var moved: bool=_drag_moved;var delta: Vector2=_drag_crossing
    var binding: Dictionary=_drag_binding.duplicate(true)
    _gesture_cleanup()
    if src<0 or not _gesture_available() or binding.get("token","")!=_bound["token"] or int(binding.get("generation",0))!=int(_bound["generation"]) or int(binding.get("iid",0))!=int(_wearing_card()["iid"]) or int(binding.get("source",-1))!=src: return
    if not moved:
        if WearingRules.unlocked(_wearing_card(),dst): _open_wearing_candidates(src)
        return
    _gesture_intent=wearing_drag_preview(src,dst,delta)
    print("A12O11A10D_DRAG "+JSON.stringify({"source":src,"target":dst,"crossing":[delta.x,delta.y],"intent":_gesture_intent}))
    if _gesture_intent.get("status")!="PREVIEW_ONLY" or int(_gesture_intent.get("code",0))!=1056 or _gesture_intent.get("dest")!=122 or _gesture_intent.get("gameplay_authorized",true) or _gesture_intent.get("session_started",true): return
    var body: Dictionary=_gesture_intent["packet"]
    var selected: int=int(_wearing_card()["iid"])
    if int(body.get("m_card_inst_id",0))!=selected or int(body.get("m_from_card_inst_id",0))!=selected or not body.get("m_from_card",false) or int(body.get("m_slot_idx",-1))!=dst: return
    if not _account.call("preview_drag",body,int(_bound["generation"]),str(_bound["token"])).get("ok",false): return
    _receipt=_account.call("confirm_drag",body,int(_bound["generation"]),str(_bound["token"]))
    if not _receipt.get("ok",false) or not _receipt.get("published",false): return
    if not _refresh_account(selected):
        _bound={};_wearing_known=false;push_error("A10D_REFRESH_FAILED")

func _o8b_submit_intent(_intent: Dictionary) -> void: return
func _o8b_candidate_intent(v: Control,intent: Dictionary) -> void:
    if not is_instance_valid(v) or v!=_wearing_page or not _can_equip() or v.get_meta("a10c_token","")!=_bound["token"] or v.get_meta("a10c_generation",0)!=int(_bound["generation"]): return
    if int(intent.get("code",0))!=1056 or not _preview_intent(intent): return
    var body: Dictionary=intent["packet"]
    var slot: int=int(v.get("target_slot"));var iid: int=int(body.get("m_fabao_inst_id",0))
    if int(body.get("m_slot_idx",-1))!=slot or not v.get("cells").has(iid) or intent!=wearing_equip_preview(slot,iid,v.get("kind")): return
    var selected: int=int(_wearing_card()["iid"])
    _receipt=_account.call("confirm_ui",1056,body,int(_bound["generation"]),str(_bound["token"]))
    if not _receipt.get("ok",false) or not _receipt.get("published",false): return
    _close_wearing_candidates(v)
    if not _refresh_account(selected):
        _bound={};_wearing_known=false;push_error("A10D_REFRESH_FAILED")

func report() -> Dictionary:
    var d: Dictionary=super.report()
    d["generation"]=int(_bound.get("generation",0));d["token"]=_bound.get("token","")
    d["display_ids"]=[]
    for i in range(_count()):
        var ix: int=int(_display.get(i,-1))
        d["display_ids"].append(int(_cards[ix]["iid"]) if ix>=0 else 0)
    d["wearing_authorized"]=_can_equip();d["scope"]="A10D_FORMMAIN_DRAG_TEST";d["last_receipt"]={"ok":_receipt.get("ok",false),"published":_receipt.get("published",false),"event_intents":_receipt.get("event_intents",[])}
    return d
func _rebuild() -> void:
    _wearing_known=_can_equip()
    _missing=_static_missing.duplicate(); _clear(_roster); _clear(_cover)
    for i in range(_count()):
        var cell:=Control.new(); cell.name="FormCell_"+str(i); cell.custom_minimum_size=Vector2(110,110); cell.mouse_filter=Control.MOUSE_FILTER_IGNORE; _roster.add_child(cell)
        var row_idx: int=int(_display.get(i,-1))
        var b: TextureButton=_button(cell,"idSprite","UIPlay/110x110card.png",Vector2(55,55),Vector2(110,110),func(): _select(row_idx),row_idx<0)
        if row_idx>=0:
            var roster_row: Dictionary=_cards[row_idx]; var cfg: Dictionary=roster_row["config"]; var color: String=str(cfg["color"])
            _image(b,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55)); _image(b,"idHeadImage","Cards/head/"+str(cfg["c_icon"])+".png",Vector2(55,55))
            _image(b,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
            _label(b,"idLevel",str(roster_row["level"]),Vector2(25,95),20,"fffbf0",Vector2(0.5,0.5),"UIFont/zhujiemiantili20haowei.fnt")
            _image(b,"idProfession","UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(95,15),Vector2(0.5,0.5),0.7)
            # UIFormMainCell.SetBtn: first five occupied cells main, later support. Empty cells hide both.
            _image(cell,"idFriendType" if i<5 else "idFormType","UIPlay/FormMain/zhuli.png" if i<5 else "UIPlay/FormMain/zhiyuan.png",Vector2(90,87))
            cell.set_meta("a7b_iid",int(roster_row["iid"]))
            if row_idx==_selected:
                var select: TextureRect=_image(cell,"idSelect","UIPlay/110x110cover.png",Vector2(54,55),Vector2(0.5,0.5),1.1)
                select.set_meta("source_z_order",1000) # local ordering, not global modal priority
        else:
            var lock: String=_locked(i)
            if not lock.is_empty(): _label(cell,"idOpenLevel",lock,Vector2(55,55),20,"bdfff1")
            else: _image(cell,"idAdd","UIPlay/DeskTop/add.png",Vector2(55,55))
    var row: Dictionary=_cards[_selected] if _selected>=0 else {}
    var slots: Array=row.get("slots",[]); var count: int=slots.size() if not row.is_empty() else 6
    _image(_cover,"idEquipBG","UIPlay/FormMain/FM_infoBG_"+str(count)+".png",Vector2(320,647*0.5-30))
    _image(_cover,"idJibanBG","UIPlay/FormMain/jiban_BG.png",Vector2(320,627))
    _image(_cover,"idJibanDecor","UIPlay/FormMain/FormMain_jiban.png",Vector2(28,574),Vector2(0,0.5))
    _image(_cover,"idClip","UIPlay/FormMain/FM_clip.png",Vector2(283,627))
    _image(_cover,"idPowerDecor","UIPlay/FormMain/FormMain_zhandouli.png",Vector2(472,610),Vector2(0,0.5))
    var inner: Control=_node(_cover,"idFabaoCover",(Vector2(640,647)-INNER)*0.5,INNER)
    _portrait(inner,row)
    var drawn: Array=[]
    for i in range(6):
        var center: Vector2=CENTERS[i]
        if count==2 and i<2: center=Vector2(60 if i==0 else 519,184)
        var cell: Control=_node(inner,"idItem"+str(i+1),center-Vector2(55,55),Vector2(110,110))
        cell.visible=i<count; cell.set_meta("cocos_center",Vector2(center.x,483-center.y))
        if i>=count: continue
        _slot(cell,row,i)
        drawn.append({"slot":i,"center":[center.x,center.y],"locked":not row.is_empty() and int(row["level"])<int(slots[i]["level_req"]),"equipped":row.get("gear",{}).has(i)})
    for i in range(3):
        var btn: TextureButton=_button(_cover,["idLianGong","idTupo","idBtnForm"][i],"UIPlay/btn-1-dis.png",Vector2(140+180*i,707),Vector2(174,68),func(): _last_intent="TRANSACTION_BLOCKED",true)
        _label(btn,"idText",["升 级","突 破","变 更"][i],Vector2(87,34),30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    if not row.is_empty() and not row["gear"].is_empty():
        _unload_button(inner)
        var unload: BaseButton=inner.find_child("idFabaoEquip",true,false) as BaseButton
        if is_instance_valid(unload): unload.disabled=not _can_unload()
    _report={"scope":"A7B_V13_FORMMAIN_READONLY" if _level>=0 else "FORMATION_UNAVAILABLE","selected":int(row.get("iid",-1)),"slots":drawn,"cell_count":_count(),"missing":_missing.duplicate(),"master_blocked":14,"gameplay_authorized":false,"stats_scope":"A7_MEMBER_FORM_ATTR_EXPLICIT_GUILD_ZERO" if not row.is_empty() else "UNKNOWN"}
    print("A11O1A_FORM_REPORT "+JSON.stringify(_report))


func _portrait(p: Control,row: Dictionary) -> void:
    # FormMain's nested 260x400 ScrollView, Menu y=60; scene_id=1 crop from UICardLargeBase.lua.
    var clip: Control=_node(p,"idPortraitClip",Vector2(157.5,-2.5),Vector2(260,400)); clip.clip_contents=true
    var card: Control=_node(clip,"idMainCard",Vector2(35,20),Vector2(190,240)); var center:=Vector2(95,120)
    var cfg: Dictionary=row.get("config",{}); var color: String=str(cfg.get("color",""))
    _image(card,"idBack","UIPlay/card_backg.png" if row.is_empty() else "UIQuality/card_backg_"+color+".png",center,Vector2(0.5,0.5),0.63)
    if not row.is_empty():
        var damage: int=int(_damage.get(int(row["iid"]),-1))
        var suffix: int=1 if damage==2 else (2 if damage==3 else 0)
        var tex: Texture2D=_tex("Cards/Alats/"+str(cfg["c_icon"])+"_"+str(suffix)+".png")
        if tex!=null:
            var region:=AtlasTexture.new(); region.atlas=tex; region.region=Rect2(tex.get_width()*0.5-96,tex.get_height()*0.5-350,180,260)
            var pic:=TextureRect.new(); pic.name="idHeadImg"; pic.texture=region; pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; pic.size=Vector2(180,260); pic.position=Vector2(5,-13); pic.mouse_filter=Control.MOUSE_FILTER_IGNORE; card.add_child(pic)
    _image(card,"idColor","UIQuality/color_null.png" if row.is_empty() else "UIQuality/colorB-"+color+".png",center,Vector2(0.5,0.5),0.6 if row.is_empty() else 0.63)
    if row.is_empty(): return
    _image(card,"idProfession","UIIcon/Profession/"+str(int(cfg["c_profession"]))+".png",Vector2(24,4))
    for i in range(mini(5,int(cfg["c_star"]))): _image(card,"idStarCon"+str(i+1),"UIPlay/CardList/star-nor.png",Vector2(27,42+28*i))
    _label(card,"idLevel","Lv."+str(row["level"]),Vector2(53,232),20,"ffffff",Vector2(0,0.5),"UIFont/zhujiemiantili20haowei.fnt")
    _label(p,"idName",str(cfg["name"]),Vector2(288.5,-34.5),25,"000000")
    var stats: Dictionary=row["stats"]
    for i in range(3):
        var icon: TextureRect=_image(p,["idTypeHp","idTypeAtt","idTypeDef"][i],["UIPlay/card_hp.png","UIPlay/prop-att.png","UIPlay/card_def.png"][i],Vector2(186,328+26*i),Vector2(0.5,0.5),0.9)
        var stat_label: Label=_label(p,["idValueHp","idValueAtt","idValueDef"][i],["血量: ","攻击: ","防御: "][i]+str(stats.get(["hp","att","def"][i],"")),Vector2(icon.position.x+36,328+26*i),25,"fffbf0",Vector2(0,0.5))
        stat_label.scale=Vector2(0.9,0.9); stat_label.position.y=328+26*i-stat_label.size.y*0.45
        icon.z_index=11; stat_label.z_index=11


func _open_unload_confirm() -> void:
    if not _can_unload() or is_instance_valid(_unload_modal) or is_instance_valid(_wearing_page) or not _panel.is_visible_in_tree(): return
    _confirm_token=str(_bound["token"]);_confirm_generation=int(_bound["generation"]);_confirm_iid=int(_wearing_card()["iid"])
    _gesture_cleanup(); _gesture_intent={}; _unload_witness=_wearing_card().duplicate(true)
    var modal: Control=_node(self,"UnequipAllConfirm_A11O2B",Vector2.ZERO,size); modal.mouse_filter=Control.MOUSE_FILTER_STOP; modal.z_index=500; _unload_modal=modal
    _unload_nine(modal,"idScreenCover","UIPlay/screencover.png",size)
    var layer: Control=_node(modal,"idLayer",(size-Vector2(537,400))*0.5,Vector2(537,400))
    _unload_nine(layer,"idFrame","UIPlay/kb-scale.png",layer.size)
    var title: TextureRect=_image(layer,"idBottomBack","UIPlay/biaotidikuang.png",Vector2(268.5,16),Vector2(0.5,1))
    _label(title,"idTitleLab","提 示",title.size*0.5,30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    _image(layer,"idActionDecor","UIPlay/kb-scale_zs.png",Vector2(268.5,393),Vector2(0.5,1))
    _label(layer,"idContent","是否卸下所有装备？",Vector2(276.5,170),25,"ffffff")
    var ok: TextureButton=_button(layer,"idOk","UIPlay/btn-1-nor.png",Vector2(268.5,366),Vector2(174,68),Callable(self,"_finish_unload_confirm").bind(true))
    ok.texture_pressed=_tex("UIPlay/btn-1-sel.png")
    _label(ok,"idText","确 定",ok.size*0.5,30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    _button(layer,"idCloseBtn","UIPlay/btn-closedlg.png",Vector2(488.5,10),Vector2(75,77),Callable(self,"_finish_unload_confirm").bind(false))

func _finish_unload_confirm(accept: bool) -> void:
    if not is_instance_valid(_unload_modal): return
    var valid: bool=_can_unload() and _wearing_card()==_unload_witness and _confirm_token==_bound.get("token","") and _confirm_generation==int(_bound.get("generation",0)) and _confirm_iid==int(_wearing_card().get("iid",-1))
    var modal: Control=_unload_modal;_unload_modal=null;_unload_witness={}
    var token: String=_confirm_token;var generation: int=_confirm_generation;var selected: int=_confirm_iid
    _confirm_token="";_confirm_generation=0;_confirm_iid=0
    modal.hide();remove_child(modal);modal.queue_free()
    if not accept or not valid: return
    _receipt=_account.call("confirm_ui",1077,{"m_card_inst_id":selected},generation,token)
    if not _receipt.get("ok",false) or not _receipt.get("published",false):
        _wearing_known=false;_update_unload_button();return
    if not _refresh_account(selected):
        _bound={};_wearing_known=false;_update_unload_button();push_error("A10D_REFRESH_FAILED")
func _back_or_close() -> void:
    if is_instance_valid(_unload_modal): return
    if is_instance_valid(_wearing_page):
        _wearing_page.call("close_page");return
    close_requested.emit()
