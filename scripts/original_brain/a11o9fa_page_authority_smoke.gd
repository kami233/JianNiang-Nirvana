extends SceneTree
const Adapter=preload("res://scripts/original_brain/original_canonical_page_authority_stage89fa.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
class Page extends Node:
    const Comparator=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
    var adapter: RefCounted
    var handle: int=-1
    var expected: Dictionary={}
    var events: Array=[]
    var ok: bool=true
    var remove_on_event: bool=false
    func observe(arg: Variant,domain: String,owner: String,event: String) -> void:
        var s: Dictionary=adapter.call("snapshot",self,handle)
        ok=ok and s.get("generation")==2 and bool(Comparator.new().call("_same",s.get("state"),expected))
        events.append({"domain":domain,"owner":owner,"event":event,"arg":arg})
        var r: Dictionary=adapter.call("submit",self,handle,"nested",[{"domain":"m_money","delta":-1}],2,str(s.get("token","")))
        ok=ok and not r.get("ok",false) and not adapter.call("close_session")
        if remove_on_event: get_parent().remove_child(self)
var total: int=0
var finished: bool=false
var last: String="INIT"
var comparator: RefCounted=Store.new()
func same(a: Variant,b: Variant) -> bool:
    return bool(comparator.call("_same",a,b))
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    last=tag
    if not ok:
        finished=true
        push_error("A11O9FA_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    total+=1
    print("A11O9FA_CHECK_PASS "+tag)
    return true
func watchdog() -> void:
    if not finished:
        push_error("A11O9FA_CHECK_FAIL WATCHDOG "+last)
        quit(3)
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(watchdog)
    call_deferred("_run")
func make_page(a: RefCounted,wanted: Dictionary) -> Page:
    var p: Page=Page.new()
    p.adapter=a
    p.expected=wanted
    root.add_child(p)
    return p
func subscribe_rows(a: RefCounted,p: Page,rows: Array) -> int:
    var seen: Dictionary={}
    for row in rows:
        var key: String=str(row["domain"])+"/"+str(row["owner"])+"/"+str(row["event"])
        if seen.has(key): continue
        var lease: int=int(a.call("subscribe",p,p.handle,row["domain"],row["owner"],row["event"],Callable(p,"observe").bind(row["domain"],row["owner"],row["event"])))
        if lease<=0: return -1
        seen[key]=lease
    return seen.size()
func exercise(c: Dictionary,mode: String) -> bool:
    var tag: String=str(c["id"])+"/"
    var p: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_f_"+str(c["id"]))
    var a: RefCounted=Adapter.new()
    var wanted: Dictionary=c["expected"]
    if mode=="COMMIT":
        var s: RefCounted=Store.new()
        if not check(s.call("attach",p) and s.call("acquire"),tag+"GENESIS_LEASE"): return false
        if not check(s.call("genesis",c["initial"]).get("ok",false) and s.call("release"),tag+"GENESIS"): return false
    if not check(not a.call("open_session","user://") and a.call("open_session",p),tag+"OPEN_FENCED"): return false
    var writer: Page=make_page(a,wanted)
    var reader: Page=make_page(a,wanted)
    var old: Page=make_page(a,wanted)
    var outsider: Page=Page.new()
    writer.handle=int(a.call("attach_page",writer,true))
    reader.handle=int(a.call("attach_page",reader,false))
    old.handle=int(a.call("attach_page",old,false))
    if not check(writer.handle>0 and reader.handle>0 and old.handle>0 and int(a.call("attach_page",reader,true))<0 and int(a.call("attach_page",outsider,true))<0 and int(a.call("attach_page",writer,true))<0,tag+"ONE_WRITER_AND_TREE_MEMBERSHIP"): return false
    outsider.free()
    var challenger: Page=make_page(a,wanted)
    if not check(int(a.call("attach_page",challenger,true))<0,tag+"FRESH_NODE_SECOND_WRITER_DENIED"): return false
    challenger.free()
    var snap: Dictionary=a.call("snapshot",writer,writer.handle)
    var generation: int=int(snap["generation"])
    var token: String=str(snap["token"])
    var tx: String=str(c["tx_id"])
    var ops: Array=c["ops"]
    if not check(generation==(1 if mode=="COMMIT" else 2) and same(snap["state"],c["initial"] if mode=="COMMIT" else wanted) and same(a.call("snapshot",reader,reader.handle),snap) and a.call("report")["trace"].is_empty(),tag+"ONE_STATE_NO_HISTORY"): return false
    var rows: Array=c["routes"]
    var first: Dictionary=rows[0]
    var n: int=subscribe_rows(a,reader,rows)
    var old_n: int=subscribe_rows(a,old,rows)
    if not check(n>0 and old_n==n and int(a.call("report")["leases"])==2*n and int(a.call("subscribe",reader,reader.handle,first["domain"],first["owner"],first["event"],Callable(writer,"observe")))<0,tag+"NODE_BOUND_CALLBACK"): return false
    if not check(a.call("snapshot",reader,writer.handle).is_empty() and not a.call("submit",reader,reader.handle,tx,ops,generation,token).get("ok",false) and not a.call("submit",reader,writer.handle,tx,ops,generation,token).get("ok",false),tag+"READ_AND_BORROWED_HANDLE_DENIED"): return false
    root.remove_child(old)
    if not check(int(a.call("report")["leases"])==n and int(a.call("report")["pages"])==2 and a.call("snapshot",old,old.handle).is_empty(),tag+"TREE_EXIT_AUTO_UNSUBSCRIBE"): return false
    old.free()
    var freed: Page=make_page(a,wanted)
    freed.handle=int(a.call("attach_page",freed,false))
    var free_lease: int=int(a.call("subscribe",freed,freed.handle,first["domain"],first["owner"],first["event"],Callable(freed,"observe").bind(first["domain"],first["owner"],first["event"])))
    if not check(free_lease>0,tag+"FREE_NODE_SUBSCRIBED"): return false
    freed.free()
    if not check(int(a.call("report")["leases"])==n and int(a.call("report")["pages"])==2,tag+"FREE_NODE_AUTO_UNSUBSCRIBE"): return false
    var stale: int=writer.handle
    root.remove_child(writer)
    if not check(int(a.call("report")["writer"])==0 and not a.call("submit",writer,stale,tx,ops,generation,token).get("ok",false),tag+"EXIT_REVOKES_WRITER"): return false
    root.add_child(writer)
    writer.handle=int(a.call("attach_page",writer,true))
    if not check(writer.handle>stale and a.call("snapshot",writer,stale).is_empty() and not a.call("submit",writer,stale,tx,ops,generation,token).get("ok",false),tag+"REENTRY_STALE_RESPONSE_DENIED"): return false
    var shot: Page=make_page(a,wanted)
    shot.handle=int(a.call("attach_page",shot,false))
    shot.remove_on_event=true
    var shot_lease: int=int(a.call("subscribe",shot,shot.handle,first["domain"],first["owner"],first["event"],Callable(shot,"observe").bind(first["domain"],first["owner"],first["event"]),-10))
    if not check(shot_lease>0 and not a.call("unsubscribe",reader,reader.handle,shot_lease),tag+"LEASE_OWNER_FENCE"): return false
    if mode=="COMMIT":
        var rejected: Dictionary=a.call("submit",writer,writer.handle,tx,ops,0,"wrong")
        if not check(not rejected.get("ok",false) and reader.events.is_empty() and same(a.call("snapshot",writer,writer.handle),snap),tag+"CAS_FAILURE_NO_DELIVERY"): return false
        var r: Dictionary=a.call("submit",writer,writer.handle,tx,ops,generation,token)
        if not check(r.get("ok",false) and r.get("published",false) and same(r.get("state"),wanted),tag+"ATOMIC_PAGE_SUBMIT",r): return false
        if not check(shot.ok and shot.events.size()==1 and not shot.is_inside_tree() and int(a.call("report")["leases"])==n and reader.ok and same(reader.events,rows),tag+"EXIT_DURING_DISPATCH_SAFE",reader.events): return false
    else:
        root.remove_child(shot)
        if not check(reader.events.is_empty() and shot.events.is_empty() and int(a.call("report")["leases"])==n,tag+"REOPEN_NO_HISTORICAL_DELIVERY"): return false
    shot.free()
    var latest: Dictionary=a.call("snapshot",reader,reader.handle)
    var count: int=reader.events.size()
    var dupe: Dictionary=a.call("submit",writer,writer.handle,tx,ops,1,"old_token")
    if not check(dupe.get("ok",false) and dupe.get("duplicate",false) and not dupe.get("published",false) and reader.events.size()==count and same(a.call("snapshot",reader,reader.handle),latest),tag+"DUPLICATE_NO_DELIVERY"): return false
    if not check(a.call("detach_page",reader,reader.handle) and not a.call("detach_page",reader,reader.handle) and int(a.call("report")["leases"])==0 and a.call("snapshot",reader,reader.handle).is_empty(),tag+"EXPLICIT_DETACH_IDEMPOTENT"): return false
    reader.free()
    var current_handle: int=writer.handle
    if not check(a.call("close_session") and int(a.call("report")["pages"])==0 and int(a.call("report")["writer"])==0 and a.call("snapshot",writer,current_handle).is_empty(),tag+"CLOSE_RELEASE_ALL"): return false
    if not check(a.call("open_session",p),tag+"REOPEN_RELEASED_DISK_LOCK"): return false
    writer.handle=int(a.call("attach_page",writer,true))
    var report: Dictionary=a.call("report")
    if not check(writer.handle>current_handle and a.call("snapshot",writer,current_handle).is_empty() and same(a.call("snapshot",writer,writer.handle)["state"],wanted) and report["trace"].is_empty() and report["master_blocked"]==14 and not report["real_ui_owner_switched"] and not report["packet_bound"],tag+"REOPEN_STALE_AND_MASTER_FENCE"): return false
    if not check(a.call("close_session"),tag+"FINAL_CLOSE"): return false
    writer.free()
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9F_MODE")
    var plan: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9F_PLAN")))
    if not check(plan is Array and plan.size()==5 and ["COMMIT","REOPEN"].has(mode),"PLAN"): return
    for c in plan:
        if not exercise(c,mode): return
    finished=true
    print("A11O9FA_PAGE_AUTHORITY_PASS mode="+mode+" checks="+str(total)+" master_blocked=14")
    quit(0)
