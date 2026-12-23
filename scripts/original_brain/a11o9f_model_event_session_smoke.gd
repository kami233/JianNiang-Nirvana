extends SceneTree
const Session=preload("res://scripts/original_brain/original_canonical_model_event_session_stage89f.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const Graph=preload("res://scripts/original_brain/original_canonical_reference_graph_stage89b.gd")
var comparator: RefCounted=Store.new()
var session: RefCounted
var wanted: Dictionary={}
var observed: Array=[]
var callback_ok: bool=true
var early_handle: int=-1
var early_count: int=0
var total: int=0
var finished: bool=false
var last: String="INIT"
func same(a: Variant,b: Variant) -> bool:
    return bool(comparator.call("_same",a,b))
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    last=tag
    if not ok:
        finished=true
        push_error("A11O9F_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9F_CHECK_PASS "+tag)
    return true
func watchdog() -> void:
    if not finished:
        push_error("A11O9F_CHECK_FAIL WATCHDOG "+last)
        quit(3)
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(watchdog)
    call_deferred("_run")
func on_event(arg: Variant,domain: String,owner: String,event: String) -> void:
    var snap: Dictionary=session.call("snapshot")
    callback_ok=callback_ok and snap.get("generation")==2 and same(snap.get("state"),wanted)
    observed.append({"domain":domain,"owner":owner,"event":event,"arg":arg})
    var rejected: Dictionary=session.call("submit","nested",[{"domain":"m_money","delta":-1}],2,str(snap.get("token","")))
    callback_ok=callback_ok and not rejected.get("ok",false) and not session.call("close_session")
func first_priority(_arg: Variant) -> void:
    early_count+=1
    callback_ok=callback_ok and observed.is_empty() and session.call("unsubscribe","one_shot",early_handle)
func root_path(id: String) -> String:
    return OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_f_"+id)
func subscriptions(rows: Array) -> int:
    var seen: Dictionary={}
    for row in rows:
        var key: String=str(row["domain"])+"/"+str(row["owner"])+"/"+str(row["event"])
        if seen.has(key): continue
        var token: int=int(session.call("subscribe","page",row["domain"],row["owner"],row["event"],Callable(self,"on_event").bind(row["domain"],row["owner"],row["event"]),0))
        if token<=0: return -1
        seen[key]=token
    return seen.size()
func exercise(c: Dictionary,mode: String) -> bool:
    var tag: String=str(c["id"])+"/"
    var p: String=root_path(c["id"])
    wanted=c["expected"]
    observed.clear()
    callback_ok=true
    early_count=0
    session=Session.new()
    if mode=="COMMIT":
        var s: RefCounted=Store.new()
        if not check(s.call("attach",p) and s.call("acquire"),tag+"GENESIS_LEASE"): return false
        var g: Dictionary=s.call("genesis",c["initial"])
        if not check(g.get("ok",false) and g.get("published",false) and s.call("release"),tag+"GENESIS"): return false
    if not check(not session.call("open_session","user://") and session.call("open_session",p) and not session.call("open_session",p),tag+"OPEN_ONCE_REAL_ROOT_DENIED"): return false
    var snap: Dictionary=session.call("snapshot")
    if not check(snap.get("generation")== (1 if mode=="COMMIT" else 2) and same(snap.get("state"),c["initial"] if mode=="COMMIT" else wanted) and session.call("report")["trace"].is_empty(),tag+"LOAD_NO_HISTORICAL_EVENTS"): return false
    var competing: RefCounted=Store.new()
    if not check(competing.call("attach",p) and not competing.call("acquire"),tag+"SOLE_WRITER"): return false
    var card_id: int=int(snap["state"]["cards"][0]["m_card_inst_id"])
    var view: Dictionary=session.call("card",card_id)
    var saved: Dictionary=view.duplicate(true)
    view["level"]=999
    var copy: Dictionary=session.call("snapshot")
    copy["state"]["resources"]["m_money"]=0
    if not check(not saved.is_empty() and same(session.call("card",card_id),saved) and same(session.call("snapshot"),snap),tag+"DETACHED_MODEL_READS"): return false
    var rows: Array=c["routes"]
    var n: int=subscriptions(rows)
    var first: Dictionary=rows[0]
    if not check(n>0 and int(session.call("report")["leases"])==n and int(session.call("subscribe","page",first["domain"],first["owner"],first["event"],Callable(self,"first_priority")))<0 and int(session.call("subscribe","wrong",first["domain"],"GForm",first["event"],Callable(self,"first_priority")))<0,tag+"OWNER_DOMAIN_DUPLICATE_FENCE"): return false
    early_handle=int(session.call("subscribe","one_shot",first["domain"],first["owner"],first["event"],Callable(self,"first_priority"),-10))
    if not check(early_handle>0 and not session.call("unsubscribe","wrong",early_handle),tag+"SCOPED_HANDLE"): return false
    var tx: String=str(c["tx_id"])
    var ops: Array=c["ops"]
    if mode=="COMMIT":
        var invalid: Dictionary=session.call("submit","invalid",[{"domain":"m_money","delta":-999999999}],1,str(snap["token"]))
        if not check(not invalid.get("ok",false) and observed.is_empty() and same(session.call("snapshot"),snap),tag+"DENIAL_NO_EVENT_OR_STATE"): return false
        var r: Dictionary=session.call("submit",tx,ops,1,str(snap["token"]))
        if not check(r.get("ok",false) and r.get("published",false) and r.get("generation")==2 and same(r.get("state"),wanted),tag+"ATOMIC_COMMIT",r): return false
        if not check(callback_ok and early_count==1 and same(observed,rows) and same(session.call("report")["trace"],rows),tag+"CALLBACK_ORDER_POSTCOMMIT_AND_NO_REENTRY",observed): return false
        if not check(int(session.call("report")["leases"])==n and not session.call("unsubscribe","one_shot",early_handle),tag+"SELF_UNSUBSCRIBE"): return false
        # Reuse the reference graph to check the precise bag/card/slot views.
        var graph: Dictionary=Graph.new().call("build_subset",wanted["cards"],wanted["bag"],wanted["forms"])
        var graph_ok: bool=graph.get("ok",false)
        for id in graph.get("gear",{}): graph_ok=graph_ok and same(session.call("gear",int(id)),graph["gear"][id])
        for id in graph.get("cards",{}): graph_ok=graph_ok and same(session.call("card",int(id)),graph["cards"][id])
        for id in graph.get("forms",{}): graph_ok=graph_ok and same(session.call("form",int(id)),graph["forms"][id])
        var initial_graph: Dictionary=Graph.new().call("build_subset",c["initial"]["cards"],c["initial"]["bag"],c["initial"]["forms"])
        for id in initial_graph.get("gear",{}):
            if not graph["gear"].has(id): graph_ok=graph_ok and session.call("gear",int(id)).is_empty()
        if not check(graph_ok,tag+"MODEL_VIEWS_EXACT"): return false
    var prior_count: int=observed.size()
    var current: Dictionary=session.call("snapshot")
    var dup: Dictionary=session.call("submit",tx,ops,1,"old_token")
    if not check(dup.get("ok",false) and dup.get("duplicate",false) and not dup.get("published",false) and dup.get("event_intents",[]).is_empty() and observed.size()==prior_count and same(session.call("snapshot"),current),tag+"DUPLICATE_NO_DELIVERY"): return false
    var conflict: Dictionary=session.call("submit",tx,[{"domain":"m_money","delta":-1}],2,str(current["token"]))
    if not check(not conflict.get("ok",false) and observed.size()==prior_count and same(session.call("snapshot"),current),tag+"CONFLICT_NO_DELIVERY"): return false
    var report: Dictionary=session.call("report")
    if not check(not report["packet_bound"] and report["master_blocked"]==14 and not report["real_event_publication"] and not report["real_ui_owner_switched"],tag+"MASTER_FENCE"): return false
    if not check(session.call("close_session") and session.call("snapshot").is_empty() and int(session.call("report")["leases"])==0 and not session.call("submit",tx,ops,2,str(current["token"])).get("ok",false),tag+"CLOSE_RELEASE_ALL"): return false
    if not check(session.call("open_session",p) and session.call("report")["trace"].is_empty() and same(session.call("snapshot")["state"],wanted),tag+"SAME_OBJECT_REOPEN_NO_HISTORY"): return false
    var renewed: int=int(session.call("subscribe","one_shot",first["domain"],first["owner"],first["event"],Callable(self,"first_priority")))
    if not check(renewed>early_handle and not session.call("unsubscribe","one_shot",early_handle) and session.call("unsubscribe","one_shot",renewed) and session.call("close_session"),tag+"STALE_HANDLE_DENIED"): return false
    session=null
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9F_MODE")
    var plan: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9F_PLAN")))
    if not check(plan is Array and plan.size()==5 and ["COMMIT","REOPEN"].has(mode),"PLAN"): return
    for c in plan:
        if not exercise(c,mode): return
    finished=true
    print("A11O9F_MODEL_EVENT_SESSION_PASS mode="+mode+" checks="+str(total)+" master_blocked=14")
    quit(0)
