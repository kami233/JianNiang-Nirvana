extends "res://scripts/original_brain/original_formal_fabaotabs_stage72.gd"
# Existing Stage72 list layout, filters and source sorting; only the enhancement route owns writes.
var _a12b_account: RefCounted
var _a12b_generation: int=0
var _a12b_token: String=""
var _b2c_pending: Dictionary={}
var _d1_pending: Dictionary={}
var _d2_pending: Dictionary={}
func bind_a12b_account(account: RefCounted) -> bool:
    if OS.get_environment("JN_O11A12B_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A12A_EXPLICIT_TEST")!="1" or account==null or _a12b_account!=null: return false
    _a12b_account=account;set_meta("o7c_skip_receipt",true);configure()
    for i in [2,3,4]:
        var btn: BaseButton=find_child("idPage"+str(i),true,false) as BaseButton
        if btn!=null: btn.disabled=not ((i==2 and _d2_enabled()) or (i==3 and _a13a_enabled()) or (i==4 and _d1_enabled()))
    return _a12b_refresh(0)
func _a12b_refresh(filter: int) -> bool:
    var v: Dictionary=_a12b_account.call("account_view")
    if v.is_empty() or int(v["generation"])<55 or v.get("real_player_bound",true) or int(v.get("master_blocked",0))!=14: return false
    var state: Dictionary=v["state"];var store: RefCounted=_a12b_account.get("_store") as RefCounted
    var catalog: RefCounted=store.get("_a10b_catalog") as RefCounted
    var entries: Array=[];var hosts: Dictionary={}
    for g in state["bag"]: entries.append({"gear":g,"host":0,"slot":-1})
    for c in state["cards"]:
        hosts[int(c["m_card_inst_id"])]=catalog.call("config","Cards",int(c["m_card_id"]))
        for sl in c["m_slots"]: entries.append({"gear":sl["m_fabao"],"host":int(c["m_card_inst_id"]),"slot":int(sl["m_slot_idx"])})
    var result: Array=[];var seen: Array=[]
    for e in entries:
        var raw: Dictionary=e["gear"];var iid: int=int(raw["m_fabao_inst_id"]);var fid: int=int(raw["m_fabao_id"]);var host_id: int=int(e["host"])
        var cfg: Dictionary=catalog.call("config","Fabaos",fid);var rt: Dictionary=_a12b_account.call("runtime_gear",iid)
        if cfg.is_empty() or rt.is_empty() or iid in seen or int(rt["level"])!=int(raw["m_level"]): return false
        seen.append(iid)
        var fb: Dictionary=cfg.duplicate(true);fb.merge(raw.duplicate(true),true);fb["power"]=rt["power"];fb["m_host"]=host_id;fb["m_slot"]=int(e["slot"])
        if _a13a_enabled() and cfg.get("element_type") in ["jp","fj","gr","yl","hd","dd"]:
            var props: Dictionary=_a12b_account.call("develop_ui_props",iid)
            if props.size()!=3: return false
            fb.merge(props,true)
        var hc: Dictionary=hosts.get(host_id,{})
        if host_id>0 and hc.is_empty(): return false
        result.append({"instance_id":iid,"config":cfg,"fabao":fb,"location":{"where":"EQUIPPED" if host_id>0 else "BAG","card":host_id,"slot":int(e["slot"])},"host_name":str(hc.get("name","")),"host_color":str(hc.get("color","white"))})
    if not store.call("_same",v,_a12b_account.call("account_view")): return false
    _all_rows=result;_a12b_generation=int(v["generation"]);_a12b_token=str(v["token"])
    _status={"ok":true,"scope":"A12B_TEST_OWNER"};_enhance_fixture_level=int(state["packet_context"]["m_level"]);_enhance_fixture_money=int(state["resources"]["m_money"])
    if _a13a_enabled():
        _develop_fixture_level=int(state["packet_context"]["m_level"])
        _develop_money=int(state["resources"]["m_money"]);_develop_gold=int(state["resources"]["m_gold"])
        _develop_owned={}
        for item in range(7011,7015): _develop_owned[str(item)]=int(state["resources"]["items"].get(str(item),0))
    if _b2c_enabled():
        _upgrade_fixture_level=int(state["packet_context"]["m_level"]);_upgrade_fixture_money=int(state["resources"]["m_money"])
        _upgrade_fixture_counts=state["resources"]["items"].duplicate(true)
        _upgrade_fixture_counts.merge(state["resources"]["chips"],true)
    if _d1_enabled(): _research_fixture_level=int(state["packet_context"]["m_level"])
    if _d2_enabled():
        _research_fixture_money=int(state["resources"]["m_money"])
        _research_fixture_counts=state["resources"]["items"].duplicate(true)
        _research_fixture_counts.merge(state["resources"]["chips"],true)
        if _research_page==2:
            _research_counts=_research_fixture_counts.duplicate(true)
            _research_qualified=true
    select_filter(filter)
    return _missing.is_empty()
func _tab_request(page: int) -> void:
    _d1_pending.clear()
    if page==1 or (page==2 and _d2_enabled()) or (page==3 and _a13a_enabled()) or (page==4 and _d1_enabled()): super._tab_request(page)
func _c1_detail_allowed(row: Dictionary) -> bool:
    if _a12b_account==null or OS.get_environment("JN_O11A14B_EXPLICIT_TEST")!="1" or _research_page not in [1,4]: return false
    if row.get("config",{}).get("element_type") in ["xb","yb","tb"]: return false
    var v: Dictionary=_a12b_account.call("account_view")
    return not v.is_empty() and int(v["generation"])==_a12b_generation and v["token"]==_a12b_token and int(v["state"]["packet_context"]["m_level"])>=6 and not v.get("real_player_bound",true) and int(v.get("master_blocked",0))==14
func _instance_request(iid: int) -> void:
    if is_instance_valid(_detail) or not is_visible_in_tree(): return
    _last_route={"ok":false,"instance_id":iid,"reason":"C1_INSTANCE_UNQUALIFIED","gameplay_authorized":false}
    for row in _rows:
        if int(row["instance_id"])!=iid or not _c1_detail_allowed(row): continue
        var rt: Dictionary=_a12b_account.call("runtime_gear",iid)
        var fb: Dictionary=row["fabao"]
        if rt.is_empty() or int(rt.get("fid",0))!=int(fb["m_fabao_id"]) or int(rt.get("level",0))!=int(fb["m_level"]) or int(rt.get("enchant_level",-1))!=int(fb["m_enchant_level"]): return
        var loc: Dictionary=rt.get("location",{})
        var wanted: Dictionary=row["location"]
        if loc.get("where")!=wanted.get("where") or (loc.get("where")=="EQUIPPED" and (int(loc.get("card",0))!=int(wanted["card"]) or int(loc.get("slot",-1))!=int(wanted["slot"]))): return
        var raw_props: Array=rt.get("props",[])
        if raw_props.size()!=3: return
        var props: Dictionary={}
        for i in range(3): props["enchant_prop_id"+str(i+1)]=int(raw_props[i])
        var d: Dictionary=DetailProjection.new().call("project_config",int(rt["fid"]),int(rt["level"]),int(rt["enchant_level"]),props)
        if not d.get("ok",false): return
        d["mode"]="OWNED_INSTANCE";d["instance_id"]=iid;d["power"]=int(rt["power"]);d["location"]=wanted.duplicate(true)
        if _open_detail(d):
            _last_route["ok"]=true;_last_route["reason"]="C1_LIVE_INSTANCE_READONLY"
        return
func _upgrade_request(iid: int) -> void:
    if not _b2c_enabled() or _research_page!=1 or not is_visible_in_tree() or is_instance_valid(_upgrade_detail): return
    for row in _rows:
        if int(row["instance_id"])!=iid or not _b2c_row_allowed(row): continue
        super._upgrade_request(iid)
        if is_instance_valid(_upgrade_detail):
            _upgrade_detail.set("_o8f_enabled",true)
            _upgrade_detail.connect("o8f_make_intent",Callable(self,"_b2c_intent").bind(_upgrade_detail))
        return
func _cell(row: Dictionary) -> void:
    super._cell(row)
    var n: Node=_list.get_node_or_null("FabaoInstance_"+str(row["instance_id"]))
    if n==null: return
    for id in ["idSprite","idFuMo"]:
        var b: BaseButton=n.find_child(id,true,false) as BaseButton
        if b!=null:
            b.disabled=not ((id=="idSprite" and ((_research_page==3 and _a13a_enabled()) or _c1_detail_allowed(row))) or (id=="idFuMo" and _research_page==1 and _b2c_row_allowed(row)))
    var enhance_btn: BaseButton=n.find_child("idLianGong",true,false) as BaseButton
    if enhance_btn!=null:
        var q: Dictionary=_a12b_account.call("enhance_offer",int(row["instance_id"]),_a12b_generation,_a12b_token)
        enhance_btn.disabled=not q.get("allowed",false)
func _enhance_request(iid: int) -> void:
    if _a12b_account==null or _research_page!=1 or is_instance_valid(_enhance_detail) or not is_visible_in_tree(): return
    var q: Dictionary=_a12b_account.call("enhance_offer",iid,_a12b_generation,_a12b_token)
    if not q.get("allowed",false): return
    for row in _rows:
        if int(row["instance_id"])!=iid: continue
        var d: Control=preload("res://scripts/original_brain/original_a12a_enhance_stage91a12a.gd").new();add_child(d)
        if not d.call("bind_enhance",_a12b_account,row):
            remove_child(d);d.queue_free();return
        _enhance_detail=d;get_node("UIFabaoTabs").hide();d.connect("close_requested",_close_enhance_detail)
        return
func _close_enhance_detail() -> void:
    var committed: bool=is_instance_valid(_enhance_detail) and _enhance_detail.get("committed")
    super._close_enhance_detail()
    if committed and not _a12b_refresh(_owned_filter): push_error("A12B_LIST_REFRESH_FAILED")

func _a13a_enabled() -> bool:
    return _a12b_account!=null and OS.get_environment("JN_O11A13A_EXPLICIT_TEST")=="1" and _a12b_account.has_method("develop_ui_enabled") and _a12b_account.call("develop_ui_enabled")
func _develop_request(iid: int) -> void:
    if not _a13a_enabled() or _research_page!=3 or _develop_fixture_level<16 or is_instance_valid(_develop_detail) or not is_visible_in_tree(): return
    var v: Dictionary=_a12b_account.call("account_view")
    if v.is_empty() or int(v["generation"])!=_a12b_generation or v["token"]!=_a12b_token: return
    for row in _rows:
        if int(row["instance_id"])!=iid: continue
        var d: Control=preload("res://scripts/original_brain/original_a13a_develop_detail_stage91a13a.gd").new();add_child(d)
        if not d.call("bind_develop",_a12b_account,row):
            remove_child(d);d.queue_free();return
        _develop_detail=d;get_node("UIFabaoTabs").hide();d.connect("close_requested",_close_develop_detail)
        return
func _close_develop_detail() -> void:
    var changed: bool=is_instance_valid(_develop_detail) and _develop_detail.get("committed")==true if _a13a_enabled() else false
    super._close_develop_detail()
    if changed and not _a12b_refresh(_develop_filter): push_error("A13A_LIST_REFRESH_FAILED")

func _next_gm_fabao_inst_id() -> int:
    var mx: int=800
    if _a12b_account!=null:
        var st: Dictionary=_a12b_account.call("account_view").get("state",{})
        for g in st.get("bag",[]):
            mx=maxi(mx,int(g.get("m_fabao_inst_id",0)))
        for c in st.get("cards",[]):
            for sl in c.get("m_slots",[]):
                mx=maxi(mx,int(sl.get("m_fabao",{}).get("m_fabao_inst_id",0)))
    return mx+1

func _b2c_enabled() -> bool:
    return _a12b_account!=null and _a12b_account.has_method("a14b2c_enabled") and _a12b_account.call("a14b2c_enabled")
func _b2c_row_allowed(row: Dictionary) -> bool:
    if not _b2c_enabled() or _upgrade_fixture_level<12: return false
    var loc: Dictionary=row.get("location",{})
    if loc.get("where")=="EQUIPPED":
        if not _a12b_account.call("a14b2c2a_enabled") or int(loc.get("card",0))<=0 or int(loc.get("slot",-1))<0 or int(loc.get("slot",-1))>5: return false
    elif loc.get("where")!="BAG": return false
    var p: RefCounted=preload("res://scripts/original_brain/original_upgrade_projection_stage79.gd").new()
    var cfg: int=int(row["fabao"]["m_fabao_id"])
    var edge: Dictionary=p.call("route",cfg)
    if _o8gd_upgrade_allowed(int(edge.get("recipe_id",0)),cfg): return true
    if not _a12b_account.call("a14b2c2b_enabled"): return false
    var proj: Dictionary=p.call("project",row,_all_rows,_upgrade_fixture_counts,_upgrade_fixture_level,_upgrade_fixture_money)
    return _o8gda_cross_allowed(row,proj) or _gdbd_equipped_cross_allowed(row,proj)
func _close_upgrade_detail() -> void:
    _b2c_pending.clear()
    super._close_upgrade_detail()
func _b2c_intent(child: Control) -> void:
    if not _b2c_enabled() or not _b2c_pending.is_empty() or child!=_upgrade_detail or not is_instance_valid(child) or child.get_parent()!=self or not child.is_visible_in_tree() or child.is_queued_for_deletion() or not child.get("_o8f_dispatching") or child.call("_m3_busy"): return
    var p: Dictionary=child.get("projection")
    var row: Dictionary={}
    for raw in _all_rows:
        if int(raw["instance_id"])==int(p.get("instance_id",0)): row=raw;break
    if row.is_empty() or not _b2c_row_allowed(row): return
    var current: Dictionary=child.get("port").call("project",row,_all_rows,_upgrade_fixture_counts,_upgrade_fixture_level,_upgrade_fixture_money)
    if current!=p: return
    var plan: Dictionary=O8FSelection.resolve(current,child.get("_m3_selected"))
    if not plan.get("ok",false) or plan.get("gate")!="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" or plan["fabao_ids"].size()!=(1 if current.get("multi_material",false) else 2) or int(plan["fabao_ids"].back())!=int(row["instance_id"]): return
    var loc: Dictionary=row["location"]
    var host: int=int(loc.get("card",0)) if loc.get("where")=="EQUIPPED" else 0
    var slot: int=int(loc.get("slot",-1)) if host>0 else 200
    var packet: Dictionary={"m_recipe_id":int(p["edge"]["recipe_id"]),"m_card_inst_id":[],"m_fabao_inst_id":plan["fabao_ids"].duplicate(),"m_equipFabao_SlotIdx":slot,"m_fabao_to_card_inst_id":host}
    var offer: Dictionary=_a12b_account.call("upgrade_ui_offer",packet,_a12b_generation,_a12b_token)
    if offer.is_empty(): return
    var ticket: String=Crypto.new().generate_random_bytes(24).hex_encode()
    if ticket.length()!=48: return
    _b2c_pending={"ticket":ticket,"generation":_a12b_generation,"token":_a12b_token,"packet":packet.duplicate(true)}
    var btn: BaseButton=child.find_child("idFabaoCreate",true,false) as BaseButton
    if btn!=null: btn.disabled=true
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_O11A14B2C1_HOLD_TEST")!="1":
        var new_iid: int=_next_gm_fabao_inst_id()
        var gain: Dictionary={"m_type":1,"m_item_id":int(offer["target"]),"m_item_inst_id":new_iid,"m_level":1}
        var ures: Dictionary
        if host>0:
            ures=a14b2c_accept(_b2c_pending["ticket"],1059,122,9002021,{"m_gain_item":gain,"m_return_item":{"m_gain_items":[]},"m_equipFabao_SlotIdx":slot,"m_fabao_to_card_inst_id":host})
        else:
            ures=a14b2c_accept(_b2c_pending["ticket"],1059,122,9002006,gain)
        if not ures.get("published",false):
            _b2c_pending.clear()
            if btn!=null: btn.disabled=false
func a14b2c_pending() -> Dictionary:
    return _b2c_pending.duplicate(true)
func a14b2c_accept(ticket: String,code: int,dest: int,response_code: int,ack: Dictionary) -> Dictionary:
    if not _b2c_enabled() or _b2c_pending.is_empty() or not is_instance_valid(_upgrade_detail) or not _upgrade_detail.is_visible_in_tree() or ticket!=_b2c_pending["ticket"] or code!=1059 or dest!=122: return {"ok":false,"reason":"B2C_CORRELATION"}
    var q: Dictionary=_b2c_pending.duplicate(true)
    var result: Dictionary=_a12b_account.call("confirm_upgrade_ui",q["packet"],response_code,ack,q["generation"],q["token"])
    if result.get("ok",false) and result.get("published",false):
        _close_upgrade_detail()
        if not _a12b_refresh(_owned_filter): push_error("B2C_LIST_REFRESH_FAILED")
    elif result.get("published",false): _close_upgrade_detail()
    return result

func _d1_enabled() -> bool:
    return _a12b_account!=null and _a12b_account.has_method("a14b2d1_enabled") and _a12b_account.call("a14b2d1_enabled")
func _sale_toggle(iid: int) -> void:
    _d1_pending.clear()
    super._sale_toggle(iid)
func _sale_open_screen() -> void:
    _d1_pending.clear()
    super._sale_open_screen()
func _sale_submit() -> void:
    if not _d1_pending.is_empty(): return
    super._sale_submit()
func _o8d_submit_sale(confirmed: bool) -> void:
    if not _d1_enabled():
        super._o8d_submit_sale(confirmed);return
    if not _d1_pending.is_empty() or _research_page!=4 or not is_visible_in_tree() or is_instance_valid(_sale_modal) or _sale_selected.is_empty(): return
    var q: Dictionary=_sale.call("quote",_all_rows,_sale_selected)
    var expected: String="HIGH_QUALITY_CONFIRMED_TRANSACTION_BLOCKED" if confirmed else "CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
    if not q.get("ok",false) or q.get("high_quality",false)!=confirmed or q.get("ids")!=_sale_intent.get("ids") or q.get("money")!=_sale_intent.get("money") or _sale_intent.get("reason")!=expected: return
    var packet: Dictionary={"m_fabao_inst_ids":q["ids"].duplicate()}
    var offer: Dictionary=_a12b_account.call("sale_ui_offer",packet,confirmed,_a12b_generation,_a12b_token)
    if offer.is_empty() or int(offer["money"])!=int(q["money"]): return
    var ticket: String=Crypto.new().generate_random_bytes(24).hex_encode()
    if ticket.length()!=48: return
    _d1_pending={"ticket":ticket,"generation":_a12b_generation,"token":_a12b_token,"packet":packet,"confirmed":confirmed,"money":q["money"]}
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_O11A14B2D1_HOLD_TEST")!="1":
        var sres: Dictionary=a14b2d1_accept(_d1_pending["ticket"],1065,122,1,null)
        if not sres.get("published",false):
            _d1_pending.clear()
func a14b2d1_pending() -> Dictionary:
    return _d1_pending.duplicate(true)
func a14b2d1_accept(ticket: String,code: int,dest: int,response: int,body: Variant) -> Dictionary:
    if not _d1_enabled() or _d1_pending.is_empty() or not is_visible_in_tree() or _research_page!=4 or is_instance_valid(_sale_modal) or ticket!=_d1_pending["ticket"] or code!=1065 or dest!=122 or response!=1 or body!=null: return {"ok":false,"reason":"D1_CORRELATION"}
    var q: Dictionary=_d1_pending.duplicate(true)
    if _sale_selected!=q["packet"]["m_fabao_inst_ids"]: return {"ok":false,"reason":"D1_SELECTION_CHANGED"}
    var result: Dictionary=_a12b_account.call("confirm_sale_ui",q["packet"],q["confirmed"],q["generation"],q["token"])
    if result.get("published",false):
        _d1_pending.clear();_sale_selected.clear();_sale_intent={}
        if not _a12b_refresh(_sale_filter): push_error("D1_SALE_REFRESH_FAILED")
    return result

func _d2_enabled() -> bool:
    return _a12b_account!=null and _a12b_account.has_method("a14b2d2_enabled") and _a12b_account.call("a14b2d2_enabled")
func _open_research_detail(row: Dictionary) -> void:
    super._open_research_detail(row)
    if _d2_enabled() and is_instance_valid(_research_detail):
        _research_detail.call("enable_o8f_make",_o8gd_research_allowed(row))
        _research_detail.connect("o8f_make_intent",Callable(self,"_d2_intent").bind(_research_detail))
func _close_research_detail() -> void:
    _d2_pending.clear()
    super._close_research_detail()
func _d2_intent(child: Control) -> void:
    if not _d2_enabled() or not _d2_pending.is_empty() or child!=_research_detail or not is_instance_valid(child) or child.get_parent()!=self or not child.is_visible_in_tree() or child.is_queued_for_deletion() or not child.get("_o8f_dispatching") or child.call("_has_child_detail") or _research_page!=2: return
    var row: Dictionary=child.get("bound")
    if not _o8gd_research_allowed(row) or row!=_research.call("preview",int(row.get("target_id",0)),_research_counts,_research_qualified) or int(row.get("state",0))!=3 or _research_fixture_money<int(row["money"]): return
    var packet: Dictionary={"m_recipe_id":int(row["recipe_id"]),"m_card_inst_id":[],"m_fabao_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}
    var offer: Dictionary=_a12b_account.call("research_ui_offer",packet,_a12b_generation,_a12b_token)
    if offer.is_empty(): return
    var ticket: String=Crypto.new().generate_random_bytes(24).hex_encode()
    if ticket.length()!=48: return
    _d2_pending={"ticket":ticket,"generation":_a12b_generation,"token":_a12b_token,"packet":packet.duplicate(true)}
    var btn: BaseButton=child.find_child("idFabaoCreate",true,false) as BaseButton
    if btn!=null: btn.disabled=true
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_O11A14B2D2_HOLD_TEST")!="1":
        var new_iid: int=_next_gm_fabao_inst_id()
        var gain: Dictionary={"m_type":1,"m_item_id":int(offer["target"]),"m_item_inst_id":new_iid,"m_level":1}
        var rres: Dictionary=a14b2d2_accept(_d2_pending["ticket"],1059,122,9002006,gain)
        if not rres.get("published",false):
            _d2_pending.clear()
            if btn!=null: btn.disabled=false
func a14b2d2_pending() -> Dictionary:
    return _d2_pending.duplicate(true)
func a14b2d2_accept(ticket: String,code: int,dest: int,response: int,ack: Dictionary) -> Dictionary:
    if not _d2_enabled() or _d2_pending.is_empty() or not is_instance_valid(_research_detail) or not _research_detail.is_visible_in_tree() or ticket!=_d2_pending["ticket"] or code!=1059 or dest!=122 or response!=9002006 or _research_page!=2: return {"ok":false,"reason":"D2_CORRELATION"}
    var q: Dictionary=_d2_pending.duplicate(true)
    var result: Dictionary=_a12b_account.call("confirm_research_ui",q["packet"],ack,q["generation"],q["token"])
    if result.get("published",false):
        _close_research_detail()
        if not _a12b_refresh(_research_filter): push_error("D2_LIST_REFRESH_FAILED")
    return result
