extends SceneTree
const Account=preload("res://scripts/original_brain/original_canonical_serial_response_stage89fd.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
var total: int=0
var done: bool=false
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        done=true
        push_error("A11O9FD_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9FD_CHECK_PASS "+tag)
    return true
func same(a: Variant,b: Variant) -> bool:
    return bool(Store.new().call("_same",a,b))
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(_watchdog)
    call_deferred("_run")
func _watchdog() -> void:
    if not done:
        push_error("A11O9FD_CHECK_FAIL WATCHDOG")
        quit(3)
func _finish(mode: String) -> void:
    done=true
    print("A11O9FD_PASS mode="+mode+" checks="+str(total)+" master_blocked=14")
    quit(0)
func _ticket(meta: String,n: int) -> String:
    var outer: Variant=JSON.parse_string(FileAccess.get_file_as_string(meta.path_join("request_%06d.json"%n)))
    if not outer is Dictionary: return ""
    var row: Variant=JSON.parse_string(outer["payload"])
    return str(row.get("ticket","")) if row is Dictionary else ""
func _issue(a: RefCounted,v: Node,h: int,w: Dictionary,route: String,s: Dictionary) -> Dictionary:
    return a.call("issue_route",route,v,h,w["tx_id"],int(w["request_code"]),122,w["packet"],int(s["generation"]),str(s["token"]))
func _accept(a: RefCounted,ticket: String,w: Dictionary) -> Dictionary:
    return a.call("accept",ticket,int(w["request_code"]),122,int(w["response_code"]),w["result"])
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9FD_MODE")
    var base: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    var path: String=base.path_join("JN_A11O9D_o9e_fd")
    var meta: String=path+"_O9FC_REQUEST"
    var c: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9FD_PLAN")))
    if not check(c is Dictionary and mode in ["WORKER","RECOVER","REOPEN","DENY"],"PLAN"): return
    var a: RefCounted=Account.new()
    if mode=="DENY":
        if not check(not a.call("open_session",root,path),"RECONCILE_DENIED"): return
        _finish(mode)
        return
    var w: Dictionary=c["wire"]
    var first: Dictionary=c["first_wire"]
    var fail: Dictionary=c["fail_wire"]
    var last: Dictionary=c["last_wire"]
    var route: String=c["route"]
    if mode=="WORKER":
        var store: RefCounted=Store.new()
        if not check(store.call("attach",path) and store.call("acquire") and store.call("genesis",c["initial"]).get("ok",false) and store.call("release"),"GENESIS"): return
    if not check(a.call("open_session",root,path),"OPEN"): return
    var v: Node=Node.new()
    root.add_child(v)
    var h: int=int(a.call("attach_view",v))
    var s: Dictionary=a.call("snapshot",v,h)
    if not check(h>0 and a.call("report")["trace"].is_empty() and not a.call("report")["real_transport"],"VIEW_FENCE"): return
    if mode=="WORKER":
        if not check(s.get("generation")==1 and same(s.get("state"),c["initial"]) and a.call("serial_count")==0,"EMPTY_HISTORY"): return
        if not check(not _issue(a,v,h,fail,"wrong_route",s).get("ok",false) and a.call("serial_count")==0,"ROUTE_DENIED"): return
        var req: Dictionary=_issue(a,v,h,fail,route,s)
        var t1: String=str(req.get("ticket",""))
        if not check(req.get("ok",false) and t1==_ticket(meta,1) and not _issue(a,v,h,first,"_o8c_begin_from_list",s).get("ok",false),"FIRST_TICKET_ONE_PENDING"): return
        if not check(not a.call("accept",t1,int(fail["request_code"]),122,2,null).get("ok",false) and a.call("durable_status")=="FAILED" and same(s,a.call("snapshot",v,h)),"FAILURE_NO_ASSET_WRITE"): return
        if not check(not _issue(a,v,h,fail,route,s).get("ok",false) and a.call("serial_count")==1,"FAILED_ID_NOT_REUSED"): return
        req=_issue(a,v,h,first,"_o8c_begin_from_list",s)
        var t2: String=str(req.get("ticket",""))
        if not check(req.get("ok",false) and t2==_ticket(meta,2) and t2!=t1 and not _accept(a,t1,fail).get("ok",false),"SECOND_TICKET_OLD_RESPONSE_DENIED"): return
        var r: Dictionary=_accept(a,t2,first)
        if not check(r.get("ok",false) and r.get("published",false) and r.get("generation")==2 and same(r.get("state"),c["mid"]) and same(a.call("report")["trace"],c["first_routes"]),"FIRST_SUCCESS",r): return
        var cur: Dictionary=a.call("snapshot",v,h)
        if not check(not _issue(a,v,h,w,route,s).get("ok",false) and a.call("serial_count")==2,"STALE_VERSION_DENIED"): return
        req=_issue(a,v,h,w,route,cur)
        var t3: String=str(req.get("ticket",""))
        if not check(req.get("ok",false) and t3==_ticket(meta,3) and t3!=t2 and not _accept(a,t2,first).get("ok",false) and same(cur,a.call("snapshot",v,h)),"LATER_PENDING_DURABLE"): return
        v.free()
        if not check(a.call("pending_ticket").get("ticket")==t3 and not a.call("close_session"),"PAGE_EXIT_PENDING"): return
        var helper: RefCounted=Store.new()
        var lease: String=helper.call("_read",path.path_join("writer.lock/owner.txt"))
        if not check(helper.call("_write_new",base.path_join("FD_READY.json"),JSON.stringify({"pid":OS.get_process_id(),"lease":lease,"generation":2})),"READY"): return
        print("A11O9FD_CUTPOINT_READY")
        while true: OS.delay_msec(50)
        return
    if mode=="RECOVER":
        var t3: String=_ticket(meta,3)
        if not check(a.call("serial_count")==3 and a.call("durable_status")=="PENDING" and a.call("pending_ticket").get("ticket")==t3 and s.get("generation")==2 and same(s.get("state"),c["mid"]),"HISTORY_AND_PENDING_RESTORED"): return
        if not check(not _accept(a,_ticket(meta,1),fail).get("ok",false) and not _accept(a,_ticket(meta,2),first).get("ok",false) and not _issue(a,v,h,last,"_o8c_begin_from_list",s).get("ok",false),"OLD_RESPONSES_AND_PARALLEL_DENIED"): return
        var r: Dictionary=_accept(a,t3,w)
        if not check(r.get("ok",false) and r.get("published",false) and r.get("generation")==3 and same(r.get("state"),c["final"]) and same(a.call("report")["trace"],c["routes"]),"LATER_SUCCESS",r): return
        var cur: Dictionary=a.call("snapshot",v,h)
        if not check(not _accept(a,t3,w).get("ok",false) and not _issue(a,v,h,first,"_o8c_begin_from_list",cur).get("ok",false) and a.call("serial_count")==3,"COMMITTED_DUPLICATE_DENIED"): return
        var req: Dictionary=_issue(a,v,h,last,"_o8c_begin_from_list",cur)
        var t4: String=str(req.get("ticket",""))
        if not check(req.get("ok",false) and t4==_ticket(meta,4) and not a.call("accept",t4,1058,122,2,null).get("ok",false) and a.call("durable_status")=="FAILED" and same(cur,a.call("snapshot",v,h)),"NEW_FAILURE_AFTER_SUCCESS"): return
    else:
        if not check(a.call("serial_count")==4 and a.call("durable_status")=="FAILED" and a.call("pending_ticket").is_empty() and s.get("generation")==3 and same(s.get("state"),c["final"]),"COMPLETE_HISTORY_REOPEN"): return
        if not check(not _issue(a,v,h,fail,route,s).get("ok",false) and not _issue(a,v,h,first,"_o8c_begin_from_list",s).get("ok",false) and not _issue(a,v,h,w,route,s).get("ok",false) and not _issue(a,v,h,last,"_o8c_begin_from_list",s).get("ok",false),"ALL_HISTORICAL_IDS_DENIED"): return
        if not check(not _accept(a,_ticket(meta,1),fail).get("ok",false) and not _accept(a,_ticket(meta,2),first).get("ok",false) and not _accept(a,_ticket(meta,3),w).get("ok",false) and not _accept(a,_ticket(meta,4),last).get("ok",false) and a.call("report")["trace"].is_empty(),"NO_HISTORICAL_DELIVERY"): return
    v.free()
    if not check(a.call("close_session"),"CLOSE"): return
    _finish(mode)
