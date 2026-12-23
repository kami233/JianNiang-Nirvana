extends SceneTree
# Test-only driver. All production computation and publication are O9E2/O9D.
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
var _done: bool=false
var _last: String="INIT"
func _initialize() -> void:
    create_timer(850.0,true,false,true).timeout.connect(_watchdog)
    call_deferred("_run")
func _watchdog() -> void:
    if not _done:
        push_error("A11O9EA_CHECK_FAIL WATCHDOG "+_last)
        quit(3)
func need(ok: bool,label: String,detail: Variant=null) -> bool:
    _last=label
    if not ok:
        _done=true
        push_error("A11O9EA_CHECK_FAIL "+label+" "+JSON.stringify(detail))
        quit(2)
    return ok
func same_state(s: RefCounted,a: Variant,b: Variant) -> bool:
    return bool(s.call("_same",a,b))
func ops(w: Dictionary) -> Array:
    return [{"kind":Store.KIND,"wire":w}]
func stable(s: RefCounted,expected: Dictionary) -> bool:
    var actual: Dictionary=s.call("load_latest")
    return actual.get("ok",false) and same_state(s,actual.get("state"),expected.get("state")) and actual.get("generation")==expected.get("generation") and actual.get("token")==expected.get("token") and same_state(s,actual.get("transactions"),expected.get("transactions"))
func one_case(c: Dictionary,mode: String,base: String) -> bool:
    var tag: String=str(c["id"])
    _last=tag
    print("A11O9EA_CASE_BEGIN "+mode+" "+tag)
    var s: RefCounted=Store.new()
    var root_path: String=base.path_join("JN_A11O9D_o9e_ea_"+tag)
    if not need(s.call("attach",root_path) and s.call("acquire"),tag+" LEASE"): return false
    var w: Dictionary=c["wire"]
    var tx: String=w["tx_id"]
    var quarantine: bool=bool(c["quarantine"])
    var g: Dictionary={}
    if mode=="COMMIT":
        g=s.call("genesis",c["initial"])
        if not need(g.get("ok",false) and g.get("published",false) and g.get("generation")==1 and same_state(s,g.get("state"),c["initial"]),tag+" GENESIS",g): return false
        if quarantine:
            var rejected: Dictionary=s.call("commit",tx,ops(w),1,str(g["token"]))
            if not need(not rejected.get("ok",false) and rejected.get("reason")=="EQUIPMENT_MAKE_RECIPE_NOT_CERTIFIED" and stable(s,g),tag+" QUARANTINE",rejected): return false
        else:
            # A response that reuses an existing gear instance must not publish.
            var bad: Dictionary=w.duplicate(true)
            if int(bad["response_code"])==9002021:
                bad["result"]["m_gain_item"]["m_item_inst_id"]=101
            else:
                bad["result"]["m_item_inst_id"]=101
            var rejected: Dictionary=s.call("commit",tx,ops(bad),1,str(g["token"]))
            if not need(not rejected.get("ok",false) and rejected.get("reason")=="EQUIPMENT_MAKE_GAIN_IDENTITY" and stable(s,g),tag+" BAD_ACK_ATOMIC",rejected): return false
            var r: Dictionary=s.call("commit",tx,ops(w),1,str(g["token"]))
            if not need(r.get("ok",false) and r.get("published",false) and r.get("generation")==2 and same_state(s,r.get("state"),c["expected"]) and same_state(s,r.get("event_intents"),c["events"]) and r.get("master_blocked")==14 and not r.get("real_player_bound",true) and not r.get("migration_authorized",true),tag+" EXACT_COMMIT",r): return false
            var dup: Dictionary=s.call("commit",tx,ops(w),1,str(g["token"]))
            if not need(dup.get("ok",false) and dup.get("duplicate",false) and not dup.get("published",true) and dup.get("event_intents",[null]).is_empty() and stable(s,r),tag+" DUPLICATE",dup): return false
            if not need(not s.call("commit",tx,ops(bad),2,str(r["token"])).get("ok",false) and stable(s,r),tag+" CONFLICT_ATOMIC"): return false
    else:
        var r: Dictionary=s.call("load_latest")
        if not need(r.get("ok",false) and r.get("generation")== (1 if quarantine else 2) and same_state(s,r.get("state"),c["expected"]),tag+" REOPEN",r): return false
        if quarantine:
            var denied: Dictionary=s.call("commit",tx,ops(w),1,str(r["token"]))
            if not need(not denied.get("ok",false) and denied.get("reason")=="EQUIPMENT_MAKE_RECIPE_NOT_CERTIFIED" and stable(s,r),tag+" QUARANTINE_REOPEN",denied): return false
        else:
            var prior: Dictionary=r.get("transactions",{}).get(tx,{})
            if not need(r["transactions"].size()==1 and same_state(s,prior.get("ops"),ops(w)) and prior.get("generation")==2,tag+" REPLAY_TX",prior): return false
            var dup: Dictionary=s.call("commit",tx,ops(w),1,"")
            if not need(dup.get("ok",false) and dup.get("duplicate",false) and not dup.get("published",true) and dup.get("event_intents",[null]).is_empty() and stable(s,r),tag+" REOPEN_RETRY",dup): return false
    if not need(s.call("release"),tag+" RELEASE"): return false
    print("A11O9EA_CASE_PASS "+mode+" "+tag)
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9EA_MODE")
    var base: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    var plan_file: String=OS.get_environment("JN_O9EA_PLAN")
    var plan: Variant=JSON.parse_string(FileAccess.get_file_as_string(plan_file))
    var record: RefCounted=Record.new()
    if not need(mode in ["COMMIT","REOPEN"] and not base.is_empty() and plan is Dictionary and plan.get("cases") is Array and not plan["cases"].is_empty() and plan["cases"].size()<=64,"PLAN"): return
    if not need(record.get("m_info")==null and not record.call("is_packet_bound") and not Store.new().call("attach","user://"),"INITIAL_MASTER_FENCE"): return
    for c in plan["cases"]:
        if not one_case(c,mode,base): return
        # Allow watchdog and host to process between cases; no real UI/model.
        await process_frame
    if not need(record.get("m_info")==null and not record.call("is_packet_bound"),"FINAL_MASTER_FENCE"): return
    _done=true
    print("A11O9EA_MATRIX_PASS mode=%s batch=%s cases=%d master_blocked=14"%[mode,str(plan["batch"]),plan["cases"].size()])
    quit(0)
