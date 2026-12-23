extends SceneTree
const Account=preload("res://scripts/original_brain/original_canonical_durable_response_stage89fc.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
var done: bool=false
var total: int=0
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        done=true
        push_error("A11O9FC_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9FC_CHECK_PASS "+tag)
    return true
func same(a: Variant,b: Variant) -> bool:
    return bool(Store.new().call("_same",a,b))
func watchdog() -> void:
    if not done:
        push_error("A11O9FC_CHECK_FAIL WATCHDOG")
        quit(3)
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(watchdog)
    call_deferred("_run")
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9FC_MODE")
    var phase: String=OS.get_environment("JN_O9FC_PHASE")
    var base: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    var path: String=base.path_join("JN_A11O9D_o9e_fc")
    var meta: String=path+"_O9FC_REQUEST"
    var c: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9FC_PLAN")))
    if not check(c is Dictionary and mode in ["WORKER","CONTENDER","RECOVER","REOPEN","FAILURE","FAILURE_REOPEN","DENY"],"PLAN"): return
    var w: Dictionary=c["wire"]
    var code: int=int(w["request_code"])
    var response: int=int(w["response_code"])
    var tx: String=str(w["tx_id"])
    var a: RefCounted=Account.new()
    if mode=="DENY" or mode=="CONTENDER":
        if not check(not a.call("open_session",root,path),"OPEN_DENIED"): return
        _finish(mode,phase)
        return
    if mode in ["WORKER","FAILURE"]:
        var store: RefCounted=Store.new()
        var witness: Dictionary={"path":path,"base":base,"attach":false,"acquire":false,"genesis":{},"release":false}
        witness["attach"]=store.call("attach",path)
        if witness["attach"]:
            witness["acquire"]=store.call("acquire")
        if witness["acquire"]:
            witness["genesis"]=store.call("genesis",c["initial"])
            witness["release"]=store.call("release")
        var g: Dictionary=witness["genesis"]
        print("A11O9FC1_GENESIS_WITNESS "+JSON.stringify({"path":path,"attach":witness["attach"],"acquire":witness["acquire"],"genesis_ok":g.get("ok",false),"reason":g.get("reason",""),"release":witness["release"]}))
        if not check(witness["attach"] and witness["acquire"] and g.get("ok",false) and witness["release"],"GENESIS",witness): return
    if not check(not a.call("open_session",root,"user://") and a.call("open_session",root,path),"OPEN"): return
    var v: Node=Node.new()
    root.add_child(v)
    var h: int=int(a.call("attach_view",v))
    var s: Dictionary=a.call("snapshot",v,h)
    var committed: bool=mode=="REOPEN" or (mode=="RECOVER" and phase=="POST_RENAME")
    if not check(h>0 and s.get("generation")== (2 if committed else 1) and same(s.get("state"),c["expected"] if committed else c["initial"]) and a.call("report")["trace"].is_empty(),"INITIAL_VIEW"): return
    if mode in ["WORKER","FAILURE"]:
        if not check(a.call("durable_status")=="NONE" and not a.call("issue",v,h,tx,code,122,w["packet"],0,str(s["token"])).get("ok",false),"STALE_ISSUE_DENIED"): return
        var req: Dictionary=a.call("issue",v,h,tx,code,122,w["packet"],int(s["generation"]),str(s["token"]))
        var ticket: String=str(req.get("ticket",""))
        if not check(req.get("ok",false) and ticket.length()==48 and FileAccess.file_exists(meta.path_join("request.json")) and a.call("durable_status")=="PENDING" and same(a.call("snapshot",v,h),s),"DURABLE_BEFORE_ACK",req): return
        v.free()
        if not check(a.call("pending_ticket").get("ticket")==ticket and not a.call("close_session"),"PAGE_EXIT_PRESERVES_DURABLE_REQUEST"): return
        if mode=="FAILURE":
            var denied: Dictionary=a.call("accept",ticket,code,122,2,null)
            if not check(not denied.get("ok",false) and a.call("durable_status")=="FAILED" and a.call("pending_ticket").is_empty() and FileAccess.file_exists(meta.path_join("failed.json")),"SOURCE_FAILURE_DURABLE"): return
            if not check(a.call("close_session"),"CLOSE"): return
            _finish(mode,phase)
            return
        if phase=="ISSUE_ONLY":
            var helper: RefCounted=Store.new()
            var lease: String=helper.call("_read",path.path_join("writer.lock/owner.txt"))
            var ready: String=base.path_join("READY_"+path.get_file()+".json")
            if not helper.call("_write_new",ready,JSON.stringify({"pid":OS.get_process_id(),"lease":lease,"phase":phase,"generation":1})):
                check(false,"READY_WRITE")
                return
            print("A11O9FC_CUTPOINT_READY ISSUE_ONLY")
            while true: OS.delay_msec(50)
        a.call("accept",ticket,code,122,response,w["result"])
        check(false,"EXPECTED_PROCESS_CUTPOINT")
        return
    var envelope: Variant=JSON.parse_string(FileAccess.get_file_as_string(meta.path_join("request.json")))
    var saved: Variant=JSON.parse_string(envelope["payload"])
    var ticket: String=str(saved["ticket"])
    if mode=="FAILURE_REOPEN":
        if not check(a.call("durable_status")=="FAILED" and a.call("pending_ticket").is_empty() and not a.call("accept",ticket,code,122,response,w["result"]).get("ok",false),"FAILURE_RESTORED_NO_WRITE"): return
    else:
        if committed:
            if not check(a.call("durable_status")=="COMMITTED" and a.call("pending_ticket").is_empty() and not a.call("accept",ticket,code,122,response,w["result"]).get("ok",false) and a.call("report")["trace"].is_empty(),"COMMITTED_RECONCILED_NO_DELIVERY"): return
        else:
            var pending: Dictionary=a.call("pending_ticket")
            if not check(a.call("durable_status")=="PENDING" and pending.get("ticket")==ticket and pending.get("tx_id")==tx and same(pending.get("packet"),w["packet"]) and pending.get("token")==s.get("token"),"PENDING_RESTORED_EXACT"): return
            if not check(not a.call("accept","wrong",code,122,response,w["result"]).get("ok",false) and not a.call("accept",ticket,code,123,response,w["result"]).get("ok",false) and not a.call("accept",ticket,code,122,response,{}).get("ok",false) and same(a.call("pending_ticket"),pending) and same(a.call("snapshot",v,h),s),"INVALID_RESPONSE_NO_WRITE"): return
            var r: Dictionary=a.call("accept",ticket,code,122,response,w["result"])
            if not check(r.get("ok",false) and r.get("published",false) and same(r.get("state"),c["expected"]) and same(a.call("report")["trace"],c["routes"]),"RECOVERED_ATOMIC_COMMIT",r): return
        var latest: Dictionary=a.call("snapshot",v,h)
        var trace: Array=a.call("report")["trace"]
        if not check(latest.get("generation")==2 and same(latest.get("state"),c["expected"]) and not a.call("accept",ticket,code,122,response,w["result"]).get("ok",false) and same(a.call("report")["trace"],trace) and same(a.call("snapshot",v,h),latest),"EXACTLY_ONCE"): return
    if not check(not a.call("issue",v,h,"another",code,122,w["packet"],int(s["generation"]),str(s["token"])).get("ok",false) and a.call("report")["master_blocked"]==14 and not a.call("report")["real_transport"],"BOUNDED_SCOPE_FENCE"): return
    v.free()
    if not check(a.call("close_session"),"CLOSE"): return
    _finish(mode,phase)
func _finish(mode: String,phase: String) -> void:
    done=true
    print("A11O9FC_PASS mode="+mode+" phase="+phase+" checks="+str(total)+" master_blocked=14")
    quit(0)
