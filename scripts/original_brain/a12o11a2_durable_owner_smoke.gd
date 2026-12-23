extends SceneTree
const Owner=preload("res://scripts/original_brain/original_guide_signin_owner_stage91a2.gd")
const Account=preload("res://scripts/original_brain/original_guide_signin_handoff_stage91a2.gd")
var owner: RefCounted=Owner.new()
var account: RefCounted=Account.new()
var checks: int=0
var active: bool=false
var finished: bool=false
var notifications: Array=[]
var reentry_denied: bool=true
func finish(code: int) -> void:
    if finished: return
    finished=true
    owner.call("close")
    if active: account.call("close_account")
    quit(code)
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A12O11A2_CHECK_FAIL "+label)
        finish(2)
        return false
    checks+=1
    print("A12O11A2_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A2_CHECK_FAIL WATCHDOG")
            finish(3))
    call_deferred("_run")
func view() -> Dictionary: return account.call("account_view")
func issue(code: int,arg: Variant) -> Dictionary: return owner.call("issue",code,arg)
func ack(p: Dictionary,code: int,body: Variant) -> Dictionary:
    return owner.call("accept",str(p.get("ticket","")),int(p.get("request",{}).get("request",-1)),122,code,body)
func row(id: int,qty: int,typ: int=2) -> Dictionary:
    return {"m_type":typ,"m_item_id":id,"m_item_inst_id":qty,"m_level":1}
func sign_body(rows: Array,gold: int=12,money: int=34) -> Dictionary:
    return {"m_gain_item_batch":{"m_gain_items":rows},"m_gain_gold":{"m_gold":gold},"m_gain_money":{"m_money":money}}
func on_event(ev: String,generation: int) -> void:
    notifications.append({"event":ev,"generation":generation,"seen_generation":view().get("generation",0),"signed_in":view().get("state",{}).get("packet_context",{}).get("m_signed_in",false)})
    reentry_denied=reentry_denied and not issue(1380,99).get("ok",false)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A2_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A2_EXPLICIT_TEST")
    if not check(not owner.call("configure") and not account.call("open_test_account",path,123),"EXPLICIT_TEST_FENCE"): return
    OS.set_environment("JN_O11A2_EXPLICIT_TEST","1")
    if not check(owner.call("configure") and account.call("open_test_account",path,123),"ACCOUNT_AND_CONTRACT"): return
    active=true
    if not check(owner.call("bind_test",account),"OWNER_BIND"): return
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    owner.connect("committed_event",Callable(self,"on_event"))
    var before: Dictionary=view()
    if mode=="COMMIT":
        if not check(before["generation"]==3 and before["state"]["resources"]["items"]["8001"]==5,"GENESIS_REUSED"): return
        var o: Dictionary=owner.call("open_options","alice","server1")
        if not check(o.get("published",false) and o["revision"]==1 and o["steps"]["GUIDE_FB1"]==1,"OPTION_INITIAL_PERSISTED"): return
        if not check(not owner.call("show_and_save","GUIDE_FB1",1,false).get("ok",false) and not owner.call("show_and_save","GUIDE_FB1",2,true).get("ok",false),"OPTION_TRIGGER_FENCE"): return
        var all_ok: bool=true
        for i in range(1,6):
            o=owner.call("show_and_save","GUIDE_FB1",i,true)
            all_ok=all_ok and o.get("published",false) and o.get("save_before_display",false) and o.get("steps",{}).get("GUIDE_FB1")==i+1 and o.get("revision")==i+1
        if not check(all_ok,"OPTION_COMPLETE_FIVE_STEPS"): return
        o=owner.call("show_and_save","GUIDE_FABAOUPGRADE",1,true)
        if not check(o.get("published",false) and o["revision"]==7 and o["steps"]["GUIDE_FABAOUPGRADE"]==2,"OPTION_INCOMPLETE_PERSISTED"): return
        o=owner.call("open_options","bob","server1")
        if not check(o.get("published",false) and o["steps"]["GUIDE_FB1"]==1 and o["revision"]==1,"OPTION_SCOPE_SEPARATION"): return
        o=owner.call("show_and_save","GUIDE_FB1",1,true)
        if not check(o.get("published",false) and o["revision"]==2 and view()==before,"LOCAL_OPTIONS_NO_ACCOUNT_WRITE"): return
        if not check(not issue(1382,"opaque").get("ok",false),"UNRESOLVED_1382_BLOCKED"): return
        var q: Dictionary=issue(1380,7)
        if not check(q.get("ok",false) and not issue(1350,0).get("ok",false) and not owner.call("accept","wrong",1380,122,1,null).get("ok",false) and owner.call("pending")["ticket"]==q["ticket"],"SESSION_IDENTITY_AND_BUSY"): return
        var res: Dictionary=ack(q,2,null)
        if not check(res.get("ok",false) and not res["accepted"] and view()==before and notifications.is_empty(),"FAIL_ACK_NO_WRITE"): return
        q=issue(1380,7)
        res=ack(q,1,null)
        if not check(res.get("published",false) and view()["generation"]==4 and owner.call("owner_read")["server_guide_step"]==7 and owner.call("owner_read")["server_guide_data"]=="" and notifications.is_empty(),"GUIDE_STEP_DURABLE_NO_EVENT"): return
        if not check(not ack(q,1,null).get("ok",false) and view()["generation"]==4,"GUIDE_DUPLICATE_TICKET"): return
        q=issue(1383,0)
        if not check(owner.call("cancel",q["ticket"]) and not ack(q,9002013,{"m_gain_items":[row(8001,2)]}).get("ok",false) and view()["generation"]==4,"CANCEL_LATE_ACK"): return
        q=issue(1383,0)
        res=ack(q,9002013,{"m_gain_items":[row(8001,2)]})
        if not check(res.get("published",false) and view()["generation"]==5 and view()["master"]["item8001"]==7 and res["event_intents"].has("Event_ItemList_Changed"),"GUIDE_RESOURCE_GAIN"): return
        var pre: Dictionary=view()
        var count: int=notifications.size()
        q=issue(1350,0)
        res=ack(q,9002018,sign_body([row(8001,3),row(156502004,999,0)]))
        if not check(not res.get("ok",false) and view()==pre and notifications.size()==count,"MIXED_UNCLOSED_OWNER_ATOMIC_DENIAL"): return
        q=issue(1350,0)
        res=ack(q,9002018,sign_body([row(8001,3)],2147483647,34))
        if not check(not res.get("ok",false) and view()==pre and notifications.size()==count,"OVERFLOW_ATOMIC_DENIAL"): return
        q=issue(1350,0)
        if not check(not owner.call("accept",q["ticket"],1350,121,9002018,sign_body([])).get("ok",false) and not owner.call("pending").is_empty(),"WRONG_DEST_REJECT"): return
        res=ack(q,9002018,sign_body([row(8001,3),row(655101001,1),row(1100000002,2),row(1200000003,2)]))
        var v: Dictionary=view()
        if not check(res.get("published",false) and v["generation"]==6 and v["master"]["money"]==12365 and v["master"]["gold"]==31 and v["master"]["item8001"]==10 and v["state"]["resources"]["chips"]["655101001"]==3,"SIGNIN_ATOMIC_RESOURCE_COMMIT"): return
        if not check(owner.call("owner_read")["signin_step"]==1 and owner.call("owner_read")["signed_in"] and not issue(1350,1).get("ok",false),"SIGNIN_STEP_AND_SAME_DAY_FENCE"): return
        var evs: Array=res["event_intents"]
        if not check(evs.size()>=7 and evs[0]=="Event_SignIn_Changed" and evs[1]=="Event_SignIn_Changed" and evs.count("Event_SignIn_Changed")==2 and evs.count("Event_Gold_Changed")==2 and evs.count("Event_Money_Changed")==2,"SOURCE_EVENT_MULTIPLICITY"): return
        var observed: Array=[]
        var post_only: bool=true
        for i in range(count,notifications.size()):
            observed.append(notifications[i]["event"])
            post_only=post_only and notifications[i]["generation"]==6 and notifications[i]["seen_generation"]==6 and notifications[i]["signed_in"]
        if not check(observed==evs and post_only and reentry_denied,"PRIVATE_POST_COMMIT_EVENT_OWNER"): return
        if not check(not ack(q,9002018,sign_body([])).get("ok",false) and view()==v,"SIGNIN_DUPLICATE_NO_WRITE"): return
        if not check(v["state"]["cards"]==before["state"]["cards"] and v["state"]["bag"]==before["state"]["bag"] and v["state"]["forms"]==before["state"]["forms"] and owner.call("owner_read")["roster"][0]["m_NowHp"]==321,"ROSTER_HP_AND_GEAR_PRESERVED"): return
        var duplicate: Dictionary=account.call("submit_test",q["ticket"],[{"kind":"GUIDE_SIGNIN_RESPONSE_V1","wire":{"tx_id":q["ticket"],"request":1350,"dest":122,"packet":{"m_step":0},"response":9002018,"body":sign_body([row(8001,3),row(655101001,1),row(1100000002,2),row(1200000003,2)])}}],5,"historical")
        if not check(duplicate.get("ok",false) and duplicate.get("duplicate",false) and not duplicate.get("published",false) and duplicate["event_intents"].is_empty() and view()==v,"DURABLE_TX_IDEMPOTENCE"): return
    else:
        if not check(before["generation"]==6 and before["master"]["money"]==12365 and before["master"]["gold"]==31 and before["master"]["item8001"]==10,"DISK_REOPEN_GENERATION6"): return
        var r: Dictionary=owner.call("owner_read")
        if not check(r["server_guide_step"]==7 and r["server_guide_data"]=="" and r["signin_step"]==1 and r["signed_in"] and r["roster"].size()==2 and r["roster"][0]["m_NowHp"]==321,"DISK_OWNER_REASSEMBLY"): return
        var o: Dictionary=owner.call("open_options","alice","server1")
        if not check(o.get("published",false) and o["revision"]==8 and o["steps"]["GUIDE_FB1"]==6 and o["steps"]["GUIDE_FABAOUPGRADE"]==1,"OPTION_REOPEN_COMPLETE_AND_ROLLBACK"): return
        o=owner.call("open_options","bob","server1")
        if not check(o.get("published",false) and o["revision"]==3 and o["steps"]["GUIDE_FB1"]==1,"OPTION_REOPEN_SCOPE"): return
        if not check(not issue(1350,1).get("ok",false) and notifications.is_empty() and view()==before,"REOPEN_NO_REPLAY_EVENTS_OR_SIGNIN"): return
    owner.call("close")
    if not check(owner.call("pending").is_empty() and not owner.call("owner_read").get("ok",false) and not owner.call("show_and_save","GUIDE_FB1",1,true).get("ok",false),"OWNER_CLOSE_FENCE"): return
    var closed: bool=account.call("close_account")
    active=false
    if not check(closed and view().is_empty(),"LEASE_RELEASE"): return
    print("A12O11A2_DURABLE_OWNER_SMOKE_PASS mode=%s checks=%d master_blocked=14"%[mode,checks])
    finish(0)
