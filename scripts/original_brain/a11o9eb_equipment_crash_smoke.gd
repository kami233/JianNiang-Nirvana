extends SceneTree
# Only launcher-created test roots. The actual O9D cutpoint and O9E publisher
# are unchanged. No real owner activation or event publication.
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const BaseStore=preload("res://scripts/original_brain/original_canonical_persistence_stage89d.gd")
const OldResource=preload("res://scripts/original_brain/original_equipment_resource_journal_stage87b.gd")
const OldEvent=preload("res://scripts/original_brain/original_equipment_event_journal_stage87d.gd")
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
var done: bool=false
var last: String="INIT"
var old_emits: int=0
func _initialize() -> void:
    create_timer(60.0,true,false,true).timeout.connect(_watchdog)
    call_deferred("_run")
func _watchdog() -> void:
    if not done:
        push_error("A11O9EB_CHECK_FAIL WATCHDOG "+last)
        quit(3)
func need(ok: bool,label: String,detail: Variant=null) -> bool:
    last=label
    if not ok:
        done=true
        push_error("A11O9EB_CHECK_FAIL "+label+" "+JSON.stringify(detail))
        quit(2)
    else:
        print("A11O9EB_CHECK_PASS "+label)
    return ok
func same(s: RefCounted,a: Variant,b: Variant) -> bool:
    return bool(s.call("_same",a,b))
func wire_ops(w: Dictionary) -> Array:
    return [{"kind":Store.KIND,"wire":w}]
func _old_event(_g: int,_t: String,_e: Array) -> void:
    old_emits+=1
func fence(record: RefCounted) -> bool:
    return record.get("m_info")==null and not record.call("is_packet_bound")
func _run() -> void:
    var mode: String=OS.get_environment("JN_O9EB_MODE")
    var phase: String=OS.get_environment("JN_O9EB_PHASE")
    var base: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    var c: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O9EB_PLAN")))
    if not need(c is Dictionary and mode in ["WORKER","CONTENDER","RECOVER","REOPEN"] and phase in ["PRE_RENAME","POST_RENAME"] and not base.is_empty(),"PLAN"): return
    var path: String=base.path_join("JN_A11O9D_o9e_eb")
    var legacy_path: String=base.path_join("JN_A11O7B_eb_legacy_probe")
    var s: RefCounted=Store.new()
    var record: RefCounted=Record.new()
    var w: Dictionary=c["wire"]
    var tx: String=w["tx_id"]
    if not need(fence(record) and not Store.new().call("attach","user://") and not Store.new().call("attach",legacy_path),"MASTER_AND_ROOT_FENCE"): return
    if not need(s.call("attach",path),"ATTACH"): return
    if mode=="WORKER":
        if not need(s.call("acquire"),"WORKER_LEASE"): return
        var g: Dictionary=s.call("genesis",c["initial"])
        if not need(g.get("ok",false) and g.get("published",false) and g.get("generation")==1 and same(s,g.get("state"),c["initial"]),"GENESIS",g): return
        # Never returns at the selected cutpoint. The parent verifies and kills.
        var result: Dictionary=s.call("commit",tx,wire_ops(w),1,str(g["token"]))
        need(false,"WORKER_RETURNED_WITHOUT_KILL",result)
        return
    var expected_gen: int=1 if mode!="REOPEN" and phase=="PRE_RENAME" else 2
    var expected_state: Dictionary=c["initial"] if expected_gen==1 else c["expected"]
    var before: Dictionary=s.call("load_latest")
    if not need(before.get("ok",false) and before.get("generation")==expected_gen and same(s,before.get("state"),expected_state),"VISIBLE_COMMITTED_STATE",before): return
    if mode=="CONTENDER":
        var base_store: RefCounted=BaseStore.new()
        if not need(not s.call("acquire") and base_store.call("attach",path) and not base_store.call("acquire"),"BOTH_CANONICAL_WRITERS_DENIED"): return
        var denied: Dictionary=s.call("commit",tx,wire_ops(w),int(before["generation"]),str(before["token"]))
        if not need(not denied.get("ok",false) and denied.get("reason")=="WRITER_LEASE_REQUIRED","CONTENDER_COMMIT_DENIED",denied): return
        var old: RefCounted=OldResource.new()
        var event_owner: RefCounted=OldEvent.new()
        event_owner.connect("committed",Callable(self,"_old_event"))
        if not need(not old.call("attach",path) and not event_owner.call("attach",path),"LEGACY_PUBLISHERS_REJECT_CANONICAL_ROOT"): return
        if not need(not old.call("commit",{},0,"").get("ok",false) and not event_owner.call("commit",{},0,"").get("ok",false) and old_emits==0,"LEGACY_NO_WRITE_NO_SIGNAL"): return
        # Positive control proves the legacy route still recognizes its own test
        # root. This is root isolation, NOT global account cutover certification.
        var control: RefCounted=OldResource.new()
        if not need(control.call("attach",legacy_path) and control.call("load_latest").get("generation")==0,"LEGACY_SEPARATE_ROOT_POSITIVE_CONTROL"): return
    elif mode=="RECOVER":
        if not need(s.call("acquire"),"RECOVERY_LEASE"): return
        var r: Dictionary=s.call("commit",tx,wire_ops(w),int(before["generation"]),str(before["token"]))
        var expected_intents: Array=c["events"] if expected_gen==1 else []
        if not need(r.get("ok",false) and r.get("generation")==2 and same(s,r.get("state"),c["expected"]) and same(s,r.get("event_intents"),expected_intents) and r.get("published",false)==(expected_gen==1) and r.get("duplicate",false)==(expected_gen==2),"RECOVERY_EXACTLY_ONCE",r): return
        var dup: Dictionary=s.call("commit",tx,wire_ops(w),1,"")
        if not need(dup.get("ok",false) and dup.get("duplicate",false) and not dup.get("published",true) and dup.get("event_intents",[null]).is_empty() and dup.get("token")==r.get("token") and same(s,dup.get("state"),c["expected"]),"RETRY_NO_DEBIT_NO_INTENTS",dup): return
        var bad: Dictionary=w.duplicate(true)
        bad["seq"]=2
        var conflict: Dictionary=s.call("commit",tx,wire_ops(bad),2,str(r["token"]))
        if not need(not conflict.get("ok",false) and conflict.get("reason")=="TX_ID_CONFLICT" and s.call("load_latest").get("token")==r.get("token"),"CONFLICT_NO_WRITE",conflict): return
        if not need(s.call("release"),"RECOVERY_RELEASE"): return
    else:
        if not need(s.call("acquire"),"REOPEN_LEASE"): return
        var prior: Dictionary=before.get("transactions",{}).get(tx,{})
        if not need(before["transactions"].size()==1 and prior.get("generation")==2 and same(s,prior.get("ops"),wire_ops(w)),"REOPEN_TX",prior): return
        var dup: Dictionary=s.call("commit",tx,wire_ops(w),1,"")
        if not need(dup.get("ok",false) and dup.get("duplicate",false) and not dup.get("published",true) and dup.get("event_intents",[null]).is_empty() and dup.get("token")==before.get("token") and same(s,dup.get("state"),c["expected"]),"REOPEN_DUPLICATE",dup): return
        if not need(s.call("release"),"REOPEN_RELEASE"): return
        var old_base: RefCounted=BaseStore.new()
        if not need(old_base.call("attach",path) and not old_base.call("load_latest").get("ok",false),"BASE_ONLY_READER_FAILS_CLOSED"): return
    if not need(fence(record),"FINAL_MASTER_FENCE"): return
    done=true
    print("A11O9EB_PASS mode="+mode+" phase="+phase+" master_blocked=14")
    quit(0)
