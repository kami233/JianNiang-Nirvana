extends SceneTree
const Adapter=preload("res://scripts/original_brain/original_guide_signin_roster_adapter_stage91a1.gd")
const Handoff=preload("res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd")
const Receipt=preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
var a: RefCounted=Adapter.new()
var account: RefCounted=Handoff.new()
var checks: int=0
var active: bool=false
var finished: bool=false
func finish(code: int) -> void:
    if finished: return
    finished=true
    a.call("close")
    if active:
        account.call("close_account")
        active=false
    quit(code)
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A12O11A1_CHECK_FAIL "+label)
        finish(2)
        return false
    checks+=1
    print("A12O11A1_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    create_timer(60.0).timeout.connect(func():
        if not finished:
            push_error("A12O11A1_CHECK_FAIL WATCHDOG")
            finish(3))
    call_deferred("_run")
func receipt_fixture() -> Dictionary:
    var port: RefCounted=Receipt.new()
    var s: Dictionary={"year":2026,"month":11,"step":0,"signed_in":false,"last_claim_day":0,"items":{},"gold":0,"money":0,"schema":1}
    for day in range(1,4):
        s["signed_in"]=false
        var row: Dictionary=port.call("_source_row",11,day)
        if row.is_empty(): return {}
        var typ: int=int(row["runtime_type"])
        var cid: int=int(row["item_id"])
        var qty: int=int(row["local_quantity"])
        var n: Dictionary=s.duplicate(true)
        n["step"]=day
        n["signed_in"]=true
        n["last_claim_day"]=day
        if typ==3: n["money"]+=qty
        elif typ==4: n["gold"]+=qty
        else: n["items"][str(cid)]=int(n["items"].get(str(cid),0))+qty
        var result: Dictionary=port.call("prepare",s,n,cid,typ,qty,day)
        if not result.get("ok",false): return {}
        s=result["state"]
    return {"ok":true,"exists":true,"state":s}
func _run() -> void:
    OS.unset_environment("JN_O11A1_EXPLICIT_TEST")
    if not check(not a.call("configure") and not a.call("local_load","u","s","").get("ok",false) and not a.call("owner_read").get("ok",false),"EXPLICIT_TEST_FENCE"): return
    OS.set_environment("JN_O11A1_EXPLICIT_TEST","1")
    if not check(a.call("configure"),"SOURCE_25_GROUPS_146_STEPS"): return
    if not check(not a.call("bind_test",account) and not a.call("owner_read").get("ok",false),"UNBOUND_OWNER_DENIED"): return
    var local: Dictionary=a.call("local_load","alice","server1","")
    if not check(local.get("ok",false) and local["steps"].size()==25 and local["steps"].values().count(1)==25 and local["key"]=="GUIDE_STR_alice_server1","LOCAL_SOURCE_INITIAL"): return
    if not check(a.call("local_load","alice","server2","")["key"]!="GUIDE_STR_alice_server1" and not a.call("local_load","","server1","").get("ok",false),"LOCAL_OPTION_SCOPE"): return
    var steps: Dictionary=local["steps"]
    if not check(not a.call("local_show",steps,"GUIDE_FB1",1,false).get("ok",false) and not a.call("local_show",steps,"GUIDE_FB1",2,true).get("ok",false),"TRIGGER_AND_EXACT_INDEX_FENCE"): return
    var shown: Dictionary=a.call("local_show",steps,"GUIDE_FB1",1,true)
    if not check(shown.get("ok",false) and shown["steps"]["GUIDE_FB1"]==2 and steps["GUIDE_FB1"]==1 and shown["save_before_display"] and not shown["published"],"SHOW_ADVANCE_BEFORE_DISPLAY"): return
    var serialized: Dictionary=a.call("local_serialize",shown["steps"])
    var loaded: Dictionary=a.call("local_load","alice","server1",serialized["raw"])
    if not check(loaded.get("ok",false) and loaded["steps"]["GUIDE_FB1"]==1,"SOURCE_INCOMPLETE_RELOAD_ROLLBACK"): return
    var complete: Dictionary=a.call("local_load","alice","server1","GUIDE_FB1=6,GUIDE_FABAOUPGRADE=19,")
    if not check(complete.get("ok",false) and complete["steps"]["GUIDE_FB1"]==6 and complete["steps"]["GUIDE_FABAOUPGRADE"]==19 and not a.call("local_show",complete["steps"],"GUIDE_FB1",6,true).get("ok",false),"SOURCE_COMPLETED_RELOAD_RETAINED"): return
    if not check(not a.call("local_load","a","s","GUIDE_FB1=7,").get("ok",false) and not a.call("local_load","a","s","GUIDE_FB1=1,GUIDE_FB1=2,").get("ok",false) and not a.call("local_load","a","s","UNKNOWN=1,").get("ok",false),"MALFORMED_OPTION_DENIED"): return
    var path: String=OS.get_environment("JN_O11A1_TEST_ROOT").path_join("JN_A11O9D_o9e_cb_account")
    if not check(account.call("open_test_account",path,123),"PERSISTED_CANONICAL_OWNER_REOPEN"): return
    active=true
    var pre: Dictionary=account.call("account_view")
    if not check(pre["generation"]==3 and pre["master"]["money"]==12325 and pre["master"]["gold"]==15,"PERSISTED_ACCOUNT_GENERATION"): return
    if not check(a.call("bind_test",account),"ADAPTER_READ_BIND"): return
    var v: Dictionary=a.call("owner_read")
    if not check(v.get("ok",false) and v["server_guide_step"]==0 and v["server_guide_data"]=="" and v["signin_step"]==0 and v["signed_in"]==false,"PACKET_CONTEXT_EXACT"): return
    var roster: Array=v["roster"]
    if not check(roster.size()==2 and roster[0]["m_card_inst_id"]==901 and roster[0]["m_card_id"]==156502004 and roster[0]["m_NowHp"]==321 and roster[1]["m_card_inst_id"]==902,"CANONICAL_ROSTER_INSTANCE_ID"): return
    roster[0]["m_NowHp"]=999
    if not check(a.call("owner_read")["roster"][0]["m_NowHp"]==321 and account.call("account_view")==pre,"DETACHED_ROSTER_NO_HEAL"): return
    var local_snap: Dictionary=receipt_fixture()
    var local_before: Dictionary=local_snap.duplicate(true)
    var lr: Dictionary=a.call("local_receipt_read",local_snap)
    if not check(lr.get("ok",false) and lr["receipt_count"]==3 and lr["rows"].size()==1 and lr["rows"][0]["card_id"]==156502004 and lr["rows"][0]["instance_id"]!=901,"LOCAL_RECEIPT_DISTINCT_IDENTITY"): return
    if not check(not lr["merge_authorized"] and not lr["spendable"] and local_snap==local_before and a.call("owner_read")["roster"].size()==2,"NO_RECEIPT_IMPORT_OR_DOUBLE_COUNT"): return
    var step: Dictionary=a.call("request_projection",1380,7)
    if not check(step.get("ok",false) and step["dest"]==122 and step["packet"]=={"m_step":7} and not a.call("request_projection",1380,256).get("ok",false),"GUIDE_STEP_WIRE"): return
    var ack: Dictionary=a.call("response_projection",step,1,null)
    if not check(ack.get("ok",false) and ack["owner_calls"]==[{"owner":"GBaseInfo","method":"SetClientGuide","args":[7]}] and not ack["published"] and a.call("owner_read")["server_guide_step"]==0,"GUIDE_STEP_SUCCESS_INTENT_ONLY"): return
    var denied: Dictionary=a.call("response_projection",step,2,null)
    if not check(denied.get("ok",false) and not denied["accepted"] and denied["owner_calls"].is_empty() and not a.call("response_projection",step,1,{}).get("ok",false),"GUIDE_STEP_FAILURE_NO_UPDATE"): return
    var data: Dictionary=a.call("request_projection",1382,"raw-source-data")
    var da: Dictionary=a.call("response_projection",data,1,null)
    if not check(da.get("callback_unresolved",false) and da["owner_calls"].is_empty() and a.call("owner_read")["server_guide_data"]=="","GUIDE_DATA_CALLBACK_UNRESOLVED"): return
    var gain: Array=[{"m_type":0,"m_item_id":221111001,"m_item_inst_id":8001,"m_level":1}]
    var gi: Dictionary=a.call("request_projection",1383,0)
    if not check(gi.get("ok",false) and gi["packet"]=={"m_guide_id":0} and not a.call("request_projection",1383,5).get("ok",false),"GUIDE_REWARD_REQUEST_SCOPE"): return
    var ga: Dictionary=a.call("response_projection",gi,9002013,{"m_gain_items":gain})
    if not check(ga.get("ok",false) and ga["owner_calls"]==[{"owner":"GMaster","method":"GainItemBatch","args":[gain,"Guide"]}] and not ga["grant_authorized"],"GUIDE_REWARD_RESPONSE_NOT_DISPLAY_TABLE"): return
    if not check(not a.call("response_projection",gi,9002013,{"m_gain_items":[{"m_item_id":221111001}]}).get("ok",false) and not a.call("response_projection",gi,9002018,{"m_gain_items":gain}).get("ok",false),"GUIDE_MALFORMED_OR_WRONG_ACK"): return
    var req: Dictionary=a.call("request_projection",1350,0)
    if not check(req.get("ok",false) and req["packet"]=={"m_step":0} and not a.call("request_projection",1350,1).get("ok",false),"SIGNIN_ZERO_BASED_SOURCE_STEP"): return
    var body: Dictionary={"m_gain_item_batch":{"m_gain_items":gain},"m_gain_gold":{"m_gold":12},"m_gain_money":{"m_money":34}}
    ack=a.call("response_projection",req,9002018,body)
    var names: Array=[]
    for row in ack.get("owner_calls",[]): names.append(row["method"])
    if not check(ack.get("ok",false) and names==["AddSignInStep","SetSignIn","GainItemBatch","AddGold","AddMoney"] and not ack["published"] and not ack["grant_authorized"],"SIGNIN_SOURCE_CALL_ORDER"): return
    body["m_gain_money"]["m_money"]=-1
    if not check(not a.call("response_projection",req,9002018,body).get("ok",false) and a.call("response_projection",req,2,null)["owner_calls"].is_empty(),"SIGNIN_BAD_OR_FAILED_RESPONSE"): return
    var stale: Dictionary=req.duplicate(true)
    stale["generation"]=2
    if not check(not a.call("response_projection",stale,9002018,body).get("ok",false),"STALE_GENERATION_DENIED"): return
    if not check(account.call("account_view")==pre and a.call("owner_read")["signin_step"]==0 and a.call("owner_read")["signed_in"]==false,"ALL_INTENTS_UNPUBLISHED"): return
    a.call("close")
    if not check(not a.call("owner_read").get("ok",false) and not a.call("request_projection",1350,0).get("ok",false),"ADAPTER_CLOSE_FENCE"): return
    var closed: bool=account.call("close_account")
    active=false
    if not check(closed and account.call("account_view").is_empty(),"OWNER_LEASE_RELEASE"): return
    print("A12O11A1_OWNER_ADAPTER_SMOKE_PASS checks=%d master_blocked=14" % checks)
    finish(0)
