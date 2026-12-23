extends SceneTree
const Account=preload("res://scripts/original_brain/original_canonical_account_response_stage89fb.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
class View extends Node:
    const Compare=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
    var router: RefCounted
    var handle: int=-1
    var expected: Dictionary={}
    var count: int=0
    var correct: bool=true
    func observe(_arg: Variant) -> void:
        count+=1
        var s: Dictionary=router.call("snapshot",self,handle)
        correct=correct and s.get("generation")==2 and bool(Compare.new().call("_same",s.get("state"),expected))
var total: int=0
var done: bool=false
var cmp: RefCounted=Store.new()
func same(a: Variant,b: Variant) -> bool:
    return bool(cmp.call("_same",a,b))
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        done=true
        push_error("A11O9FB_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9FB_CHECK_PASS "+tag)
    return true
func watchdog() -> void:
    if not done:
        push_error("A11O9FB_CHECK_FAIL WATCHDOG")
        quit(3)
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(watchdog)
    call_deferred("_run")
func make_view(a: RefCounted,wanted: Dictionary) -> View:
    var v: View=View.new()
    v.router=a
    v.expected=wanted
    root.add_child(v)
    v.handle=int(a.call("attach_view",v))
    return v
func issue(a: RefCounted,v: View,wire: Dictionary,tx: String,view: Dictionary) -> Dictionary:
    return a.call("issue",v,v.handle,tx,int(wire["request_code"]),122,wire["packet"],int(view["generation"]),str(view["token"]))
func exercise(c: Dictionary,mode: String) -> bool:
    var tag: String=str(c["id"])+"/"
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_f_"+str(c["id"]))
    var w: Dictionary=c["wire"]
    var code: int=int(w["request_code"])
    var response: int=int(w["response_code"])
    var tx: String=str(w["tx_id"])
    if mode=="COMMIT":
        var store: RefCounted=Store.new()
        if not check(store.call("attach",path) and store.call("acquire"),tag+"GENESIS_LEASE"): return false
        if not check(store.call("genesis",c["initial"]).get("ok",false) and store.call("release"),tag+"GENESIS"): return false
    var a: RefCounted=Account.new()
    if not check(not a.call("open_session",root,"user://") and a.call("open_session",root,path),tag+"ACCOUNT_OPEN"): return false
    var v: View=make_view(a,c["expected"])
    var reader: View=make_view(a,c["expected"])
    var s: Dictionary=a.call("snapshot",v,v.handle)
    if not check(v.handle>0 and reader.handle>0 and s.get("generation")== (1 if mode=="COMMIT" else 2) and same(s.get("state"),c["initial"] if mode=="COMMIT" else c["expected"]) and a.call("report")["trace"].is_empty(),tag+"VIEWS_AND_STATE"): return false
    var first: Dictionary=c["routes"][0]
    var n: int=0
    for row in c["routes"]:
        if row["domain"]==first["domain"] and row["owner"]==first["owner"] and row["event"]==first["event"]: n+=1
    if not check(int(a.call("subscribe",reader,reader.handle,first["domain"],first["owner"],first["event"],Callable(reader,"observe")))>0 and int(a.call("subscribe",v,v.handle,first["domain"],first["owner"],first["event"],Callable(v,"observe")))>0,tag+"VIEW_SUBSCRIPTIONS"): return false
    if mode=="COMMIT":
        var bad: Dictionary=a.call("issue",v,reader.handle,tx,code,122,w["packet"],int(s["generation"]),str(s["token"]))
        if not check(not bad.get("ok",false) and not a.call("issue",v,v.handle,tx,code,122,w["packet"],0,str(s["token"])).get("ok",false),tag+"BORROWED_OR_STALE_DENIED"): return false
        var failed: Dictionary=issue(a,v,w,"source_failed",s)
        if not check(failed.get("ok",false) and not a.call("accept",failed["ticket"],code,122,2,null).get("ok",false) and a.call("pending_ticket").is_empty() and same(a.call("snapshot",reader,reader.handle),s),tag+"SOURCE_FAILURE_NO_WRITE"): return false
        var req: Dictionary=issue(a,v,w,tx,s)
        var ticket: String=str(req.get("ticket",""))
        if not check(req.get("ok",false) and ticket.length()==48 and not issue(a,reader,w,"competing",s).get("ok",false) and not a.call("close_session"),tag+"ONE_PENDING_ACCOUNT_OWNS"): return false
        var leaked: Dictionary=a.call("pending_ticket")
        leaked["packet"].clear()
        if not check(same(a.call("pending_ticket")["packet"],w["packet"]) and same(a.call("snapshot",reader,reader.handle),s),tag+"DETACHED_PENDING_NO_WRITE"): return false
        var old_handle: int=v.handle
        root.remove_child(v)
        if not check(a.call("snapshot",v,old_handle).is_empty() and a.call("report")["leases"]==1 and a.call("pending_ticket")["ticket"]==ticket,tag+"PAGE_EXIT_PRESERVES_REQUEST"): return false
        root.add_child(v)
        v.handle=int(a.call("attach_view",v))
        if not check(v.handle>0 and v.handle!=old_handle and a.call("snapshot",v,old_handle).is_empty() and not issue(a,v,w,"competing",s).get("ok",false),tag+"REENTRY_NO_NEW_REQUEST"): return false
        if not check(not a.call("accept","wrong",code,122,response,w["result"]).get("ok",false) and not a.call("accept",ticket,code,123,response,w["result"]).get("ok",false) and not a.call("accept",ticket,code,122,999,w["result"]).get("ok",false) and a.call("pending_ticket")["ticket"]==ticket,tag+"WRONG_RESPONSE_RETAINS_PENDING"): return false
        if not check(not a.call("accept",ticket,code,122,response,{}).get("ok",false) and same(a.call("snapshot",reader,reader.handle),s) and reader.count==0,tag+"INVALID_BODY_NO_WRITE"): return false
        v.free()
        var r: Dictionary=a.call("accept",ticket,code,122,response,w["result"])
        if not check(r.get("ok",false) and r.get("published",false) and r.get("generation")==2 and same(r.get("state"),c["expected"]) and a.call("pending_ticket").is_empty(),tag+"LATE_RESPONSE_ATOMIC",r): return false
        if not check(reader.correct and reader.count==n and same(a.call("report")["trace"],c["routes"]),tag+"LIVE_READER_POSTCOMMIT",a.call("report")): return false
        if not check(not a.call("accept",ticket,code,122,response,w["result"]).get("ok",false) and reader.count==n,tag+"DUPLICATE_NO_WRITE_OR_EVENT"): return false
        v=make_view(a,c["expected"])
    else:
        if not check(not a.call("accept","stale_ticket",code,122,response,w["result"]).get("ok",false) and reader.count==0,tag+"REOPEN_NO_PENDING_OR_HISTORY"): return false
    var latest: Dictionary=a.call("snapshot",v,v.handle)
    if not check(latest.get("generation")==2 and same(latest.get("state"),c["expected"]) and not issue(a,v,w,tx,latest).get("ok",false),tag+"COMMITTED_ID_FENCED"): return false
    var report: Dictionary=a.call("report")
    if not check(report.get("master_blocked")==14 and not report.get("real_player_bound",true) and not report.get("real_transport",true),tag+"MASTER_AND_TRANSPORT_FENCE"): return false
    v.free()
    reader.free()
    if not check(a.call("close_session") and not a.call("report")["active"] and a.call("report")["pages"]==0,tag+"ACCOUNT_CLOSE"): return false
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9F_MODE")
    var plan: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9F_PLAN")))
    if not check(plan is Array and plan.size()==4 and mode in ["COMMIT","REOPEN"],"PLAN"): return
    for c in plan:
        if not exercise(c,mode): return
    done=true
    print("A11O9FB_ACCOUNT_RESPONSE_PASS mode="+mode+" checks="+str(total)+" master_blocked=14")
    quit(0)
