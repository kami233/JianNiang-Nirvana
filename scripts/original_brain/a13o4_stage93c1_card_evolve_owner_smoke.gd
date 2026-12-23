extends SceneTree
# Same formal Main and A11B account; synthetic 1164 ack harness only, no invented CardUpgrade UI.
var main: Node
var account: RefCounted
var store: RefCounted
var checks: int=0
var finished: bool=false
var mode: String=""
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
        push_error("93C1_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("93C1_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func row(iid: int) -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func runtime_card(iid: int) -> Dictionary:
    var bridge: RefCounted=account.get("_master") as RefCounted
    var rt: RefCounted=bridge.get("_runtime") as RefCounted
    var index: RefCounted=rt.get("_live_index") as RefCounted
    return index.call("card_by_inst_id",iid).duplicate(true)
func unchanged(v: Dictionary) -> bool:
    var a: Dictionary=head()
    return int(a["generation"])==int(v["generation"]) and a["token"]==v["token"] and same(a["state"],v["state"])

const PACKET={"m_forms":[],"m_main_card_inst_id":905,"m_make_item":{"m_card_inst_id":[908,905],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":10987}}
func quote(packet: Dictionary,v: Dictionary) -> Dictionary:
    return account.call("evolve93_quote",packet,int(v["generation"]),str(v["token"]))
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93C1_MODE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(main.get("_a5_ui_account")==null and mode in ["COMMIT","REOPEN"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==(103 if mode=="REOPEN" else 101) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    if mode=="COMMIT":
        var c: Dictionary=runtime_card(905)
        if not check(int(c["m_card_id"])==156502004 and int(c["m_level"])==2 and int(c["m_exp"])==150 and [int(c["hp"]),int(c["att"]),int(c["def"]) ]==[624,314,158],"START_ATTR",c): return
        if not check(not account.call("provision_evolve93_test",101,"wrong_token").get("ok",false) and unchanged(start),"STALE_SETUP_DENIED"): return
        var seeded: Dictionary=account.call("provision_evolve93_test",101,str(start["token"]))
        if not check(seeded.get("published",false) and int(head()["generation"])==102 and int(row(908).get("m_card_id",0))==156502004,"STOCK_COMMIT",seeded.get("reason")): return
        var v: Dictionary=head()
        var q: Dictionary=quote(PACKET,v)
        if not check(q.get("cost")==3000 and q.get("recipe_id")==10987 and q.get("target_id")==156502104 and q.get("material")==908 and q.get("items",{}).size()==4,"SOURCE_RECIPE",q): return
        var bad: Dictionary=PACKET.duplicate(true)
        bad["m_make_item"]["m_card_inst_id"]=[903,905]
        if not check(quote(bad,v).is_empty(),"PROTECTED_ID_DENIED"): return
        bad["m_make_item"]["m_card_inst_id"]=[904,905]
        if not check(quote(bad,v).is_empty(),"FORM_ID_DENIED"): return
        bad["m_make_item"]["m_card_inst_id"]=[905,905]
        if not check(quote(bad,v).is_empty(),"SELF_DENIED"): return
        bad=PACKET.duplicate(true);bad["m_make_item"]["m_recipe_id"]=10988
        if not check(quote(bad,v).is_empty(),"WRONG_RECIPE_DENIED"): return
        var altered: Dictionary=v["state"].duplicate(true)
        for item in altered["cards"]:
            if int(item["m_card_inst_id"])==908: item["m_protected"]=true
        if not check(store.call("evolve93_offer",altered,PACKET).is_empty(),"PROTECTED_FLAG_DENIED"): return
        altered=v["state"].duplicate(true);altered["resources"]["items"]["351000001"]=4
        if not check(store.call("evolve93_offer",altered,PACKET).is_empty(),"STOCK_DENIED"): return
        altered=v["state"].duplicate(true);altered["resources"]["m_money"]=2999
        if not check(store.call("evolve93_offer",altered,PACKET).is_empty(),"MONEY_DENIED"): return
        altered=v["state"].duplicate(true)
        for item in altered["cards"]:
            if int(item["m_card_inst_id"])==905: item["m_NowDamagedState"]=3
        if not check(store.call("evolve93_offer",altered,PACKET).is_empty(),"HEAVY_DAMAGE_DENIED"): return
        if not check(account.call("evolve93_issue",PACKET,102,"wrong_token").is_empty() and unchanged(v),"STALE_ISSUE_DENIED"): return
        var pending: Dictionary=account.call("evolve93_issue",PACKET,102,str(v["token"]))
        if not check(pending.get("request_code")==1164 and pending.get("dest")==122 and same(pending.get("packet"),PACKET) and str(pending.get("ticket","")).length()==32,"NATIVE_1164",pending): return
        var ticket: String=str(pending["ticket"])
        if not check(account.call("evolve93_issue",PACKET,102,str(v["token"])).is_empty(),"DUP_ISSUE_DENIED"): return
        if not check(not account.call("evolve93_accept","wrong",1164,122,1,null).get("ok",false) and not account.call("evolve93_accept",ticket,1055,122,1,null).get("ok",false) and not account.call("evolve93_accept",ticket,1164,121,1,null).get("ok",false) and not account.call("evolve93_accept",ticket,1164,122,9002010,null).get("ok",false) and not account.call("evolve93_accept",ticket,1164,122,1,{}).get("ok",false) and unchanged(v),"WRONG_ACK_DENIED"): return
        if not check(not account.call("evolve93_accept",ticket,1164,122,2,null).get("ok",false) and unchanged(v),"REMOTE_NG_DENIED"): return
        pending=account.call("evolve93_issue",PACKET,102,str(v["token"]))
        if not check(not pending.is_empty() and pending["ticket"]!=ticket,"REISSUE"): return
        ticket=str(pending["ticket"])
        var result: Dictionary=account.call("evolve93_accept",ticket,1164,122,1,null)
        if not check(result.get("published",false) and int(head()["generation"])==103,"COMMIT_1164",result.get("reason")): return
        var after: Dictionary=head()
        if not check(not account.call("evolve93_accept",ticket,1164,122,1,null).get("ok",false) and unchanged(after),"DUP_ACK_DENIED"): return
    var r: Dictionary=row(905);var rc: Dictionary=runtime_card(905)
    if not check(int(r.get("m_card_id",0))==156502104 and int(rc.get("m_card_id",0))==156502104 and int(r.get("m_card_inst_id",0))==905,"SAME_INSTANCE_NEW_CFG",r): return
    if not check(int(r["m_level"])==2 and int(r["m_exp"])==150 and int(rc["m_level"])==2 and int(rc["m_exp"])==150,"LEVEL_EXP_PRESERVED",r): return
    if not check(int(r["m_NowHp"])==597 and int(r["m_NowMaxHp"])==603 and int(r["m_NowDamagedState"])==0 and int(r["m_bt_level"])==0 and r["m_slots"].is_empty(),"FIELDS_PRESERVED",r): return
    if not check([int(rc["hp"]),int(rc["att"]),int(rc["def"]) ]==[722,363,182],"MASTER_BASE_ATTR",rc): return
    var a: Dictionary=account.call("attributes",905)
    if not check(a.get("ok",false),"ATTR_PORT",a): return
    if not check(row(908).is_empty() and runtime_card(908).is_empty() and head()["state"]["cards"].size()==5,"MATERIAL_CARD_CONSUMED"): return
    if not check(same(head()["state"]["resources"]["items"],{"8001":14}) and int(head()["state"]["resources"]["m_money"])==2542 and int(head()["state"]["resources"]["m_gold"])==1,"RESOURCE_CONSUMED"): return
    var old: Dictionary=account.call("attributes",901)
    if not check(old.get("ok",false) and [int(old["hp"]),int(old["att"]),int(old["def"]) ]==[2820,708,404],"FORMATION_UNCHANGED",old): return
    var roster: Dictionary=account.call("roster_read")
    if not check(roster.get("ok",false) and roster["rows"].size()==5 and roster["token"]==head()["token"],"ROSTER_PARITY"): return
    var button: BaseButton=main.get("quick_buttons").get("idJianJi") as BaseButton
    if button==null: button=main.get("button_nodes").get("idJianJi") as BaseButton
    if button!=null and not button.disabled: button.pressed.emit()
    var page: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(page) and page.find_child("CardInstance_905",true,false)!=null and page.find_child("CardInstance_908",true,false)==null,"FORMAL_ROSTER_ENTRY"): return
    var detail: Dictionary=page.call("detail_read",905)
    if not check(detail.get("render_ok",false) and detail.get("token")==head()["token"] and same(detail.get("attributes"),a),"FORMAL_DETAIL_PARITY",detail.get("reason")): return
    if not check(main.get("_a5_ui_account")==account and account.get("_store")==store and int(head()["generation"])==103 and int(head()["master_blocked"])==14 and not head()["real_player_bound"],"SAME_OWNER"): return
    var vfinal: Dictionary=head()
    print("93C1_WITNESS "+JSON.stringify({"generation":vfinal["generation"],"token":vfinal["token"],"state":vfinal["state"],"master_blocked":vfinal["master_blocked"],"real_player_bound":vfinal["real_player_bound"],"base":[rc["hp"],rc["att"],rc["def"]],"attrs":a,"formation":old}))
    print("93C1_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
