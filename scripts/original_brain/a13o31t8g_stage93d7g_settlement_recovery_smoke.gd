extends SceneTree
# Launcher-owned private fault injection only. No production Store changes.
const StoreG=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const PreviewG=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
var store: RefCounted
var checks: int=0
func _initialize() -> void:
    create_timer(600.0,true,false,true).timeout.connect(func():quit(3))
    call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D7G_CHECK_FAIL "+tag)
        if store!=null and store.call("_owns"): store.call("release")
        quit(2);return false
    checks+=1;print("93D7G_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func head() -> Dictionary: return store.call("load_latest")
func submit(op: Dictionary) -> Dictionary: return store.call("commit",op["tx_id"],[op],int(op["base_generation"]),op["base_token"])
func deny(r: Dictionary) -> bool: return not r.get("ok",false) and not r.get("published",false)
func save_witness(mode: String,phase: String,h: Dictionary,op: Dictionary,first: Dictionary) -> bool:
    var row: Dictionary={"mode":mode,"phase":phase,"generation":h["generation"],"token":h["token"],"state":h["state"],"transactions":h["transactions"].size(),"orphans":h["orphans"],"settlement":h["transactions"].get(op["tx_id"],{}),"first_published":first.get("published",false),"first_duplicate":first.get("duplicate",false),"first_events":first.get("event_intents",[]),"real_player_bound":false,"master_blocked":14}
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8G_WITNESS"),FileAccess.WRITE)
    if f==null:return false
    f.store_string(JSON.stringify(row));f.flush();f.close();return true
func matches(h: Dictionary,n: int,f: Dictionary,input: Dictionary) -> bool:
    if not h.get("ok",false) or h.get("real_player_bound",true) or h.get("master_blocked")!=14 or h.get("published",true):return false
    if int(h.get("generation",0))!=n or h.get("token")!=input["token_"+str(n)] or h["transactions"].size()!=n-1:return false
    if not same(h["state"],f["prepared"] if n==287 else f["expected"]):return false
    if not same(h["transactions"].get(f["setup_key"],{}),input["setup"]):return false
    if n==287:return not h["transactions"].has(f["key"])
    return same(h["transactions"].get(f["key"],{}),input["settlement"])
func duplicate_ok(r: Dictionary,h: Dictionary) -> bool:
    return r.get("ok",false) and r.get("duplicate",false) and not r.get("published",true) and int(r.get("original_generation",0))==288 and r.get("original_token")==h["token"] and r.get("event_intents",["MISSING"]).is_empty() and same(r.get("state"),h["state"])
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_T8G_MODE")
    var phase: String=OS.get_environment("JN_O13_T8G_PHASE")
    if not ck(OS.get_environment("JN_O13_T8G_EXPLICIT_TEST")=="1" and mode in ["CUT","CONTENDER","OBSERVE","RECOVER","FINAL"] and phase in ["PRE_RENAME","POST_RENAME"] and (OS.get_environment("JN_O9D_CUTPOINT")==phase if mode=="CUT" else OS.get_environment("JN_O9D_CUTPOINT").is_empty()),"MODE"):return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    store=StoreG.new()
    if not ck(store.call("attach",path) and store.call("t8f_scope"),"ATTACH_SCOPE"):return
    if mode=="CONTENDER":
        if not ck(not store.call("acquire") and not store.call("_owns"),"LIVE_LOCK_FENCE"):return
        print("93D7G_PASS mode="+mode+" checks="+str(checks));quit(0);return
    var f: Dictionary=store.call("t8f_fixture")
    var input: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8G_INPUT")))
    var current: Dictionary=head()
    if not ck(input is Dictionary and not f.is_empty() and current.get("ok",false) and current.get("master_blocked")==14 and not current.get("real_player_bound",true),"PRIVATE_HEAD"):return
    var op: Dictionary=input["settlement"]["ops"][0]
    if not ck(op.get("tx_id")==f["key"] and op.get("base_token")==input["token_287"] and op.get("base_generation")==287 and input["settlement"]["generation"]==288,"RECORDED_OP"):return
    if mode=="CUT":
        if not ck(matches(current,287,f,input) and current["orphans"]==0,"HEAD_V287"):return
        var preview: RefCounted=PreviewG.new()
        var candidate: Dictionary=preview.call("candidate_d",current["state"],f["plan"],f["config"],287,current["token"])
        if not ck(candidate.get("ok",false) and same(candidate.get("receipt"),op["receipt"]) and same(candidate.get("state"),f["expected"]),"FRESH_RECEIPT"):return
        if not ck(store.call("acquire") and store.call("_owns"),"LEASE"):return
        if not ck(OS.get_environment("JN_O13_T8F_WRITE")=="1","ARM_CUTPOINT"):return
        # Existing Store will block at _cutpoint. Parent validates READY and kills
        # only the exact Popen child. Returning is a test failure, not a PASS.
        var unexpected: Dictionary=submit(op)
        print("93D7G_UNEXPECTED_RETURN "+JSON.stringify(unexpected))
        push_error("93D7G_CHECK_FAIL CUTPOINT_RETURNED");quit(2);return
    var n: int=288 if mode=="FINAL" or phase=="POST_RENAME" else 287
    if not ck(matches(current,n,f,input),"PHASE_HEAD"):return
    if mode=="OBSERVE":
        if not ck(current["orphans"]==(1 if phase=="PRE_RENAME" else 0),"ORPHAN_COUNT"):return
        if not ck(not store.call("acquire") and not store.call("_owns"),"STALE_LOCK_FENCE"):return
        if not ck(deny(submit(op)),"NO_LEASE_COMMIT"):return
        if not ck(same(head(),current),"READ_UNCHANGED"):return
        if not ck(save_witness(mode,phase,current,op,{}),"WITNESS"):return
        print("93D7G_PASS mode="+mode+" checks="+str(checks));quit(0);return
    if not ck(current["orphans"]==0,"ORPHAN_FREE"):return
    if not ck(store.call("acquire") and store.call("_owns"),"RECOVERY_LEASE"):return
    var first: Dictionary={}
    if mode=="RECOVER":
        first=submit(op)
        var good: bool=duplicate_ok(first,current) if n==288 else first.get("ok",false) and first.get("published",false) and not first.get("duplicate",false) and int(first.get("generation",0))==288 and first.get("token")==input["token_288"] and same(first.get("state"),f["expected"]) and same(first.get("event_intents"),f["events"])
        if not ck(good,"RETRY_OUTCOME"):return
        current=head()
        if not ck(matches(current,288,f,input) and current["orphans"]==0,"POST_REPLAY_V288"):return
    if not ck(duplicate_ok(submit(op),current),"DUPLICATE_NO_REWARD"):return
    var altered: Dictionary=op.duplicate(true);altered["receipt"]["candidate_sha256"]="c".repeat(64)
    if not ck(submit(altered).get("reason")=="TX_ID_CONFLICT" and same(head(),current),"SAME_ID_CONFLICT"):return
    if not ck(store.call("release") and not store.call("_owns"),"RELEASE"):return
    if not ck(same(head(),current),"FINAL_REPLAY"):return
    if not ck(save_witness(mode,phase,current,op,first),"WITNESS"):return
    print("93D7G_PASS mode="+mode+" checks="+str(checks));quit(0)
