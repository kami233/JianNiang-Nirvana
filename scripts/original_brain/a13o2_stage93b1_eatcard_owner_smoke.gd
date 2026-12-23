extends SceneTree
# Same formal Main and A11B account; synthetic ack harness only, no invented EatCard UI.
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
        push_error("93B1_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("93B1_CHECK_PASS "+tag);return true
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
func quote(ids: Array,v: Dictionary) -> Dictionary:
    return account.call("growth93_quote",{"m_card_inst_id":905,"m_target_card_inst_id":ids},int(v["generation"]),str(v["token"]))
func unchanged(v: Dictionary) -> bool:
    var a: Dictionary=head()
    return int(a["generation"])==int(v["generation"]) and a["token"]==v["token"] and same(a["state"],v["state"])
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93B1_MODE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(main.get("_a5_ui_account")==null and mode in ["COMMIT","REOPEN"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==(101 if mode=="REOPEN" else 99) and int(start["master_blocked"])==14 and not start["real_player_bound"],"HEAD"): return
    if mode=="COMMIT":
        var c: Dictionary=runtime_card(905)
        if not check(int(c["m_level"])==1 and int(c["m_exp"])==0 and [int(c["hp"]),int(c["att"]),int(c["def"]) ]==[597,301,150],"START_ATTR",c): return
        if not check(not account.call("provision_growth93_test",99,"wrong_token").get("ok",false) and unchanged(start),"STALE_SETUP_DENIED"): return
        var seeded: Dictionary=account.call("provision_growth93_test",99,str(start["token"]))
        if not check(seeded.get("published",false) and int(head()["generation"])==100 and int(row(906).get("m_card_id",0))==111101001 and int(row(907).get("m_card_id",0))==121101001,"STOCK_COMMIT",seeded.get("reason")): return
        var v: Dictionary=head()
        var q: Dictionary=quote([906,907],v)
        if not check(q.get("cost")==200 and q.get("gain_exp")==300 and q.get("preview_level")==2 and q.get("preview_exp")==150 and not q.get("high_quality",true),"SOURCE_QUOTE",q): return
        var q1: Dictionary=quote([906],v)
        if not check(q1.get("cost")==100 and q1.get("gain_exp")==150 and q1.get("preview_exp")==0,"EXACT_LEVEL_BOUNDARY"): return
        if not check(quote([903,906],v).is_empty() and quote([904,906],v).is_empty() and quote([901,906],v).is_empty() and quote([905,906],v).is_empty() and quote([906,906],v).is_empty() and quote([999,906],v).is_empty() and quote([],v).is_empty() and unchanged(v),"MATERIAL_DENIED"): return
        var protected_state: Dictionary=v["state"].duplicate(true)
        for item in protected_state["cards"]:
            if int(item["m_card_inst_id"])==906: item["m_protected"]=true
        var packet: Dictionary={"m_card_inst_id":905,"m_target_card_inst_id":[906,907]}
        if not check(store.call("growth93_offer",protected_state,packet).is_empty(),"PROTECTED_FLAG_DENIED"): return
        if not check(account.call("growth93_quote",packet,100,"wrong_token").is_empty(),"STALE_QUOTE_DENIED"): return
        var request: Dictionary=account.call("growth93_issue",packet,100,str(v["token"]))
        if not check(request.get("request_code")==1055 and request.get("dest")==122 and same(request.get("packet"),packet) and not str(request.get("ticket","")).is_empty(),"NATIVE_1055",request): return
        var ticket: String=str(request["ticket"])
        var ack: Dictionary={"m_new_level":2,"m_new_exp":150}
        if not check(account.call("growth93_issue",packet,100,str(v["token"])).is_empty(),"SINGLE_PENDING"): return
        if not check(not account.call("growth93_accept","wrong_ticket",1055,122,9002010,ack).get("ok",false) and not account.call("growth93_accept",ticket,1056,122,9002010,ack).get("ok",false) and not account.call("growth93_accept",ticket,1055,123,9002010,ack).get("ok",false) and unchanged(v),"CORRELATION_DENIED"): return
        if not check(not account.call("growth93_accept",ticket,1055,122,2,{}).get("ok",false) and unchanged(v),"REMOTE_NG_UNCHANGED"): return
        request=account.call("growth93_issue",packet,100,str(v["token"]))
        if not check(not request.is_empty(),"REISSUE"): return
        ticket=str(request["ticket"])
        if not check(not account.call("growth93_accept",ticket,1055,122,9002010,{"m_new_level":3,"m_new_exp":150}).get("ok",false) and not account.call("growth93_accept",ticket,1055,122,9002010,{"m_new_level":2,"m_new_exp":151}).get("ok",false) and unchanged(v),"WRONG_ACK_DENIED"): return
        var done: Dictionary=account.call("growth93_accept",ticket,1055,122,9002010,ack)
        if not check(done.get("published",false) and int(head()["generation"])==101,"COMMIT_9002010",done.get("reason")): return
        var final: Dictionary=head()
        if not check(not account.call("growth93_accept",ticket,1055,122,9002010,ack).get("ok",false) and unchanged(final),"DUPLICATE_DENIED"): return
    var r: Dictionary=row(905);var rc: Dictionary=runtime_card(905)
    if not check(int(r.get("m_level",0))==2 and int(r.get("m_exp",0))==150 and int(rc.get("m_level",0))==2 and int(rc.get("m_exp",0))==150,"LEVEL_EXP",r): return
    if not check(int(r["m_NowHp"])==597 and int(r["m_NowMaxHp"])==603 and int(r["m_NowDamagedState"])==0,"HP_FIELDS_PRESERVED",r): return
    if not check([int(rc["hp"]),int(rc["att"]),int(rc["def"]) ]==[624,314,158],"MASTER_BASE_ATTR",rc): return
    var a: Dictionary=account.call("attributes",905)
    if not check(a.get("ok",false),"ATTR_PORT",a): return
    if not check(row(906).is_empty() and row(907).is_empty() and runtime_card(906).is_empty() and runtime_card(907).is_empty() and head()["state"]["cards"].size()==5,"MATERIALS_CONSUMED"): return
    if not check(int(head()["state"]["resources"]["m_money"])==2542 and int(head()["state"]["resources"]["m_gold"])==1,"MONEY"): return
    var old: Dictionary=account.call("attributes",901)
    if not check(old.get("ok",false) and [int(old["hp"]),int(old["att"]),int(old["def"]) ]==[2820,708,404],"FORMATION_UNCHANGED",old): return
    var roster: Dictionary=account.call("roster_read")
    if not check(roster.get("ok",false) and roster["rows"].size()==5 and roster["token"]==head()["token"],"ROSTER_PARITY",roster.get("reason")): return
    var button: BaseButton=main.get("quick_buttons").get("idJianJi") as BaseButton
    if button==null: button=main.get("button_nodes").get("idJianJi") as BaseButton
    if button!=null and not button.disabled: button.pressed.emit()
    var page: Control=main.get("native_page_layer") as Control
    if not check(is_instance_valid(page) and page.find_child("CardInstance_905",true,false)!=null and page.find_child("CardInstance_906",true,false)==null and page.find_child("CardInstance_907",true,false)==null,"FORMAL_ROSTER_ENTRY"): return
    var detail: Dictionary=page.call("detail_read",905)
    if not check(detail.get("render_ok",false) and detail.get("token")==head()["token"] and same(detail.get("attributes"),a),"FORMAL_DETAIL_PARITY",detail.get("reason")): return
    if not check(main.get("_a5_ui_account")==account and account.get("_store")==store and int(head()["generation"])==101 and int(head()["master_blocked"])==14 and not head()["real_player_bound"],"SAME_OWNER"): return
    var vfinal: Dictionary=head()
    print("93B1_WITNESS "+JSON.stringify({"generation":vfinal["generation"],"token":vfinal["token"],"state":vfinal["state"],"master_blocked":vfinal["master_blocked"],"real_player_bound":vfinal["real_player_bound"],"base":[rc["hp"],rc["att"],rc["def"]],"attrs":a,"formation":old}))
    print("93B1_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
