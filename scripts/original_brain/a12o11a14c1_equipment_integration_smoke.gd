extends SceneTree
# Real Main.tscn and native button signals. No alternate game, extra account or stock.
var main: Node
var account: RefCounted
var store: RefCounted
var checks: int=0
var finished: bool=false
var mode: String=""
var cap: String=""
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if finished: return
    finished=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null:
            if not main.call("detach_a5_test_ui"): code=2
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        push_error("A14C1_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("A14C1_CHECK_PASS "+tag);return true
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if not is_instance_valid(b) or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func entry(id: String) -> bool:
    if is_instance_valid(page()): return false
    var b: BaseButton=main.get("quick_buttons").get(id) as BaseButton
    if b==null: b=main.get("button_nodes").get(id) as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return is_instance_valid(page())
func close_page() -> void:
    main.call("_close_native_page");await process_frame
func shot(stem: String) -> bool:
    if cap.is_empty(): return true
    var t: int=Time.get_ticks_usec()
    await process_frame;await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(cap.path_join(stem+".png"))==OK
    print("A14C1_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0));return ok
func gear(iid: int) -> Dictionary: return account.call("runtime_gear",iid)
func location(iid: int,slot: int) -> bool:
    var d: Dictionary=gear(iid).get("location",{})
    return d.get("where")=="BAG" if slot<0 else d.get("where")=="EQUIPPED" and int(d.get("card",0))==901 and int(d.get("slot",-1))==slot
func formation() -> bool:
    if not entry("idZhenXing"): return false
    var p: Control=page()
    return tap(p.find_child("FormCell_1",true,false),"idSprite") and int(p.call("report")["selected"])==901 and p.get("_account")==account
func formation_parity() -> bool:
    var p: Control=page();var v: Dictionary=head();var attrs: Dictionary=account.call("attributes",901);var rep: Dictionary=p.call("report")
    if not attrs.get("ok",false) or rep.get("token")!=v["token"] or int(rep.get("generation",0))!=int(v["generation"]) or int(rep.get("selected",0))!=901: return false
    for i in range(3):
        var l: Label=p.find_child(["idValueHp","idValueAtt","idValueDef"][i],true,false) as Label
        if not is_instance_valid(l) or l.text!=["血量: ","攻击: ","防御: "][i]+str(attrs[["hp","att","def"][i]]): return false
    var slots: Array=rep.get("slots",[])
    if slots.size()!=6: return false
    for i in range(6):
        if bool(slots[i].get("equipped",false))!=(i in [0,2,5]): return false
    var row: Dictionary=p.call("_wearing_card")
    return int(row["gear"][5]["instance_id"])==725
func detail(iid: int,expected_power: int) -> bool:
    var p: Control=page();var node: Control=p.find_child("FabaoInstance_"+str(iid),true,false) as Control
    if not tap(node,"idSprite"): return false
    var d: Control=p.get("_detail") as Control
    if not is_instance_valid(d): return false
    var b: Dictionary=d.get("bound");var rt: Dictionary=gear(iid)
    var power: Label=d.find_child("idPower",true,false).find_child("idOldValue",true,false) as Label
    return b.get("mode")=="OWNED_INSTANCE" and int(b.get("instance_id",0))==iid and int(b.get("fabao_id",0))==int(rt["fid"]) and int(b.get("power",0))==expected_power and b.get("location",{}).get("where")==rt["location"]["where"] and is_instance_valid(power) and power.text==str(expected_power) and d.get("missing")==[] and not p.get_node("UIFabaoTabs").visible
func close_detail() -> bool:
    return tap(page().get("_detail"),"idWinClose") and not is_instance_valid(page().get("_detail")) and page().get_node("UIFabaoTabs").visible
func witness() -> void:
    var v: Dictionary=head();var g: Dictionary={}
    for iid in [709,712,713,724,725]: g[str(iid)]=gear(iid)
    print("A14C1_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"gear":g,"attrs":account.call("attributes",901),"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func historical_payload(path: String,generation: int) -> Dictionary:
    var envelope: Variant=store.call("_parse",FileAccess.get_file_as_string(path.path_join("commit_%06d.json" % generation)))
    if not envelope is Dictionary: return {}
    var payload: Variant=store.call("_parse",str(envelope.get("payload","")))
    return payload if payload is Dictionary else {}
func gain_probe(path: String,generation: int,iid: int) -> bool:
    var prior: Dictionary=historical_payload(path,generation-1)
    var current: Dictionary=historical_payload(path,generation)
    if prior.is_empty() or current.is_empty(): return false
    var old_ops: Array=current["ops"]
    var old_result: Dictionary=store.call("_derive",prior["state"],old_ops)
    if not old_result.get("ok",false) or not same(old_result["state"],current["state"]) or not same(old_result["event_intents"],current["event_intents"]): return false
    var ops: Array=old_ops.duplicate(true)
    ops[0]["kind"]="A14B2D3B3_ASSISTANT_UPGRADE_ACK_V2"
    var expected: Dictionary=current["state"].duplicate(true)
    var loc: Dictionary=store.call("_a10b_location",expected,iid)
    if loc.is_empty() or int(loc["gear"]["m_enchant_level"])!=0: return false
    loc["gear"]["m_enchant_level"]=1
    var new_result: Dictionary=store.call("_derive",prior["state"],ops)
    return new_result.get("ok",false) and same(new_result["state"],expected) and same(new_result["event_intents"],current["event_intents"])
func assistant_attrs(a: Dictionary,hp: int,flat: float) -> bool:
    return a.get("ok",false) and int(a.get("hp",0))==hp and int(a.get("att",0))==708 and int(a.get("def",0))==404 and is_equal_approx(float(a.get("gear",{}).get("flat",{}).get("hp",-1.0)),flat)
func _run() -> void:
    mode=OS.get_environment("JN_O11A14C1_MODE");cap=OS.get_environment("JN_O11A14C1_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=owner();store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==(99 if mode=="REOPEN" else 97) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    if mode!="REOPEN":
        if mode!="VISUAL":
            if not check(gain_probe(path,96,724),"V2_EQUIPPED_GAIN"): return
            if not check(gain_probe(path,97,725),"V2_BAG_GAIN"): return
        var old_attr: Dictionary=account.call("attributes",901)
        if not check(assistant_attrs(old_attr,1380,0.0) and int(gear(724)["enchant_level"])==0 and int(gear(725)["enchant_level"])==0,"OLD_UNINITIALIZED"): return
        var repair: Dictionary=account.call("correct_c1h2_assistant_gain",97,start["token"])
        if not check(repair.get("published",false) and int(head()["generation"])==98 and int(gear(724)["enchant_level"])==1 and int(gear(725)["enchant_level"])==1 and location(724,5) and location(725,-1) and assistant_attrs(account.call("attributes",901),1688,308.7),"GAIN_INIT_CORRECTED",repair.get("reason")): return
    if not check(formation(),"FORMATION_ENTRY"): return
    if mode!="REOPEN":
        if not check(location(724,5) and location(725,-1),"START_OWNERS"): return
        var before_attr: Dictionary=account.call("attributes",901)
        var p: Control=page();var slot: Control=p.call("_gesture_cell",5) as Control
        if not check(tap(slot,"idWearingTap"),"ASSISTANT_SLOT"): return
        var cand: Control=p.get("_wearing_page") as Control
        if not check(is_instance_valid(cand) and cand.get("kind")=="tb" and cand.get("cells").has(725) and not cand.get("cells").has(724),"ASSISTANT_CANDIDATES"): return
        var intent: Dictionary=p.call("wearing_equip_preview",5,725,"tb")
        var packet: Dictionary={"m_card_inst_id":901,"m_fabao_inst_id":725,"m_from_card_inst_id":0,"m_from_card":false,"m_slot_idx":5}
        if not check(intent.get("code")==1056 and same(intent.get("packet"),packet),"NATIVE_1056",intent): return
        if not check(await shot("Assistant_Candidates"),"CANDIDATE_CAPTURE"): return
        if not check(tap(cand.get("cells")[725],"idItemPutUpBtn"),"WEAR_PRESS"): return
        await process_frame
        if not check(int(head()["generation"])==99 and location(725,5) and location(724,-1) and not is_instance_valid(p.get("_wearing_page")),"WEAR_COMMIT",p.call("report")): return
        var after_attr: Dictionary=account.call("attributes",901)
        if not check(assistant_attrs(before_attr,1688,308.7) and assistant_attrs(after_attr,2820,1440.6),"ASSISTANT_ATTR_DELTA",{"before":before_attr,"after":after_attr}): return
        if not check(same(start["state"]["resources"],head()["state"]["resources"]),"NO_COST"): return
    if not check(assistant_attrs(account.call("attributes",901),2820,1440.6) and int(gear(724)["enchant_level"])==1 and int(gear(725)["enchant_level"])==1,"FINAL_ASSISTANT_ATTR"): return
    if not check(formation_parity(),"FORMATION_PARITY"): return
    if mode!="REOPEN":
        if not check(await shot("Formation_After"),"FORMATION_CAPTURE"): return
    await close_page()
    if mode!="VISUAL":
        if not check(entry("idJianJi"),"ROSTER_ENTRY"): return
        var d: Dictionary=page().call("detail_read",901);var slots: Array=d.get("slots",[])
        if not check(d.get("render_ok",false) and d.get("token")==head()["token"] and slots.size()==6 and int(slots[5]["fabao"]["m_fabao_inst_id"])==725 and int(slots[0]["fabao"]["m_fabao_inst_id"])==712 and int(slots[2]["fabao"]["m_fabao_inst_id"])==709 and same(d["attributes"],account.call("attributes",901)),"ROSTER_DETAIL_PARITY",d.get("reason")): return
        await close_page()
    if not check(entry("idZhuangBei") and page().get("_a12b_account")==account and page().get("_a12b_token")==head()["token"],"ORDINARY_ENTRY"): return
    if not check(detail(713,84),"BAG_DETAIL"): return
    if mode!="REOPEN":
        if not check(await shot("Ordinary_Detail"),"DETAIL_CAPTURE"): return
    if not check(close_detail(),"DETAIL_RETURN"): return
    if mode!="VISUAL":
        if not check(detail(712,406) and close_detail(),"EQUIPPED_DETAIL"): return
        if not check(tap(page(),"idPage2") and int(page().get("_research_page"))==2 and tap(page(),"idPage3") and int(page().get("_research_page"))==3 and tap(page(),"idPage4") and int(page().get("_research_page"))==4,"ORDINARY_TABS_RETAINED"): return
        if not check(page().find_child("FabaoInstance_713",true,false)!=null and page().find_child("FabaoInstance_712",true,false)==null and page().find_child("FabaoInstance_724",true,false)==null,"ORDINARY_SALE_DOMAIN"): return
        if not check(detail(713,84) and close_detail(),"SALE_DETAIL"): return
    await close_page()
    if not check(entry("idZhuShou") and page().get("_d3b1_account")==account and page().get("_d3b1_token")==head()["token"],"ASSISTANT_ENTRY"): return
    if not check(page().find_child("AssistantInstance_724",true,false)!=null and page().find_child("AssistantInstance_725",true,false)!=null and page().find_child("AssistantInstance_713",true,false)==null and location(725,5) and location(724,-1),"ASSISTANT_READBACK"): return
    if not check(tap(page(),"idPage2") and page().find_child("AssistantInstance_724",true,false)!=null and page().find_child("AssistantInstance_725",true,false)==null,"ASSISTANT_SALE_DOMAIN"): return
    if mode!="REOPEN":
        if not check(await shot("Assistant_Sale"),"ASSISTANT_CAPTURE"): return
    if not check(owner()==account and account.get("_store")==store and int(head()["generation"])==99 and int(head()["master_blocked"])==14 and not head()["real_player_bound"],"SAME_OWNER"): return
    witness()
    print("A14C1_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
