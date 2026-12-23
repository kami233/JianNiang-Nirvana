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
func bind_a9a_account(account: RefCounted) -> bool:
    if OS.get_environment("JN_O11A9A_EXPLICIT_TEST")!="1" or _account!=null or account==null or account.get_script()!=preload("res://scripts/original_brain/original_a9a_wearing_account_stage91a9a.gd"): return false
    _account=account
    return _refresh_account(901)
func _refresh_account(selected: int) -> bool:
    var v: Dictionary=_account.call("account_view")
    if v.is_empty() or int(v["generation"]) not in [17,18] or v["real_player_bound"] or v["master_blocked"]!=14: return false
    var state: Dictionary=v["state"]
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
    if ids!=[901,902,904]: return false
    _display=display;_damage=damage;_bound={"generation":int(v["generation"]),"token":v["token"]}
    if not super.bind_fixture(rows,12): return false
    for i in range(_cards.size()): _cards[i]["stats"]=attrs[i]
    _selected=ids.find(selected)
    if not _project_inventory(state): return false
    _rebuild()
    var queue_btn: BaseButton=_panel.find_child("idListBtn",true,false) as BaseButton
    if is_instance_valid(queue_btn): queue_btn.disabled=true
    return _missing.is_empty()
func _can_unload() -> bool: return false
func _can_equip() -> bool:
    if _account==null or int(_bound.get("generation",0))!=17 or _selected<0 or _selected>=_cards.size(): return false
    var row: Dictionary=_cards[_selected]
    if int(row["iid"])!=901 or not row["gear"].is_empty(): return false
    var v: Dictionary=_account.call("account_view")
    return not v.is_empty() and v["token"]==_bound["token"] and int(v["generation"])==17
func _project_inventory(state: Dictionary) -> bool:
    var result: Array=[];var seen: Array=[]
    var entries: Array=[]
    for g in state["bag"]: entries.append({"g":g,"host":0,"slot":-1})
    for c in state["cards"]:
        for sl in c["m_slots"]: entries.append({"g":sl["m_fabao"],"host":int(c["m_card_inst_id"]),"slot":int(sl["m_slot_idx"])})
    for entry in entries:
        var g: Dictionary=entry["g"]
        var iid: int=int(g["m_fabao_inst_id"]);var fid: int=int(g["m_fabao_id"]);var lv: int=int(g["m_level"])
        var cfg: Dictionary=_catalog.call("config","Fabaos",fid)
        if iid<=0 or iid in seen or cfg.is_empty() or lv<1 or lv>int(cfg.get("lvlimit",0)): return false
        seen.append(iid);result.append({"m_fabao_id":fid,"m_fabao_inst_id":iid,"m_level":lv,"m_host":entry["host"],"m_slot":entry["slot"],"m_enchant_level":int(g["m_enchant_level"]),"color":str(cfg["color"]),"element_type":str(cfg["element_type"]),"skill":str(cfg.get("skill",""))})
    if seen.size()!=6 or not 702 in seen: return false
    _wearing_rows=result;return true
func _select(index: int) -> void:
    if is_instance_valid(_wearing_page): return
    super._select(index)
func _input(_event: InputEvent) -> void: return
func bind_fixture(_rows: Array,_player_level: int) -> bool: return false
func bind_wearing_inventory_fixture(_rows: Array) -> bool: return false
func _wearing_slot_hit(cell: Control,i: int) -> void:
    if i==0 and _can_equip(): super._wearing_slot_hit(cell,i)
func _open_wearing_candidates(slot: int) -> bool:
    if slot!=0 or not _can_equip() or is_instance_valid(_wearing_page) or not _panel.is_visible_in_tree() or wearing_route_preview(slot)!="WEARING_LIST": return false
    var v: Control=preload("res://scripts/original_brain/original_a9a_wearing_list_stage91a9a.gd").new()
    add_child(v)
    if not v.call("configure",self,slot):
        remove_child(v);v.queue_free();return false
    v.set_meta("a9a_token",_bound["token"]);v.set_meta("a9a_generation",17)
    _wearing_page=v;_wearing_panel_was_visible=_panel.visible;_panel.hide();return true
func _open_queue() -> void: return
func _gesture_available() -> bool: return false
func _o8b_submit_intent(_intent: Dictionary) -> void: return
func _o8b_candidate_intent(v: Control,intent: Dictionary) -> void:
    if not is_instance_valid(v) or v!=_wearing_page or not _can_equip() or v.get_meta("a9a_token","")!=_bound["token"] or v.get_meta("a9a_generation",0)!=17: return
    if intent.get("status")!="PREVIEW_ONLY" or intent.get("code")!=1056 or intent.get("dest")!=122 or intent.get("gameplay_authorized",true) or intent.get("session_started",true): return
    var body: Dictionary=intent.get("packet",{})
    if body!={"m_card_inst_id":901,"m_fabao_inst_id":702,"m_from_card_inst_id":0,"m_from_card":false,"m_slot_idx":0}: return
    _receipt=_account.call("confirm_equip",body,17,str(_bound["token"]))
    if not _receipt.get("ok",false) or not _receipt.get("published",false): return
    _close_wearing_candidates(v)
    if not _refresh_account(901):
        _wearing_known=false;push_error("A9A_REFRESH_FAILED")

func report() -> Dictionary:
    var d: Dictionary=super.report()
    d["generation"]=int(_bound.get("generation",0));d["token"]=_bound.get("token","")
    d["display_ids"]=[]
    for i in range(_count()):
        var ix: int=int(_display.get(i,-1))
        d["display_ids"].append(int(_cards[ix]["iid"]) if ix>=0 else 0)
    d["wearing_authorized"]=_can_equip();d["scope"]="A9A_FORMMAIN_WEARING_ONLY";d["last_receipt"]={"ok":_receipt.get("ok",false),"published":_receipt.get("published",false),"event_intents":_receipt.get("event_intents",[])}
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
        if is_instance_valid(unload): unload.disabled=true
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


func _open_unload_confirm() -> void: return
func _finish_unload_confirm(_accept: bool) -> void: return
func _back_or_close() -> void:
    if is_instance_valid(_wearing_page):
        _wearing_page.call("close_page");return
    close_requested.emit()
