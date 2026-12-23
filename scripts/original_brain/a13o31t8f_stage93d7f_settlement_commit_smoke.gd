extends SceneTree
const FStore=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const FPreview=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
const FIdentity=preload("res://scripts/original_brain/original_battle_identity_preflight_stage93d7e.gd")
const FIXTURE="res://legacy_ui/original_brain/T8F_PRIVATE_SETTLEMENT_FIXTURE.json"
var checks: int=0
var store: RefCounted
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D7F_CHECK_FAIL "+tag)
        if store!=null and store.call("_owns"): store.call("release")
        quit(2);return false
    checks+=1;print("93D7F_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(360.0,true,false,true).timeout.connect(func():quit(3))
    call_deferred("_run")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func head() -> Dictionary: return store.call("load_latest")
func commit_op(op: Dictionary) -> Dictionary: return store.call("commit",op["tx_id"],[op],int(op["base_generation"]),op["base_token"])
func denied(r: Dictionary) -> bool: return not r.get("ok",false) and not r.get("published",false)
func witness(path: String,row: Dictionary) -> bool:
    var f: FileAccess=FileAccess.open(path,FileAccess.WRITE)
    if f==null: return false
    f.store_string(JSON.stringify(row));f.close();return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_T8F_MODE")
    if not ck(mode in ["COMMIT","REOPEN"],"MODE"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    store=FStore.new()
    if not ck(store.call("attach",path) and store.call("t8f_scope"),"ATTACH_SCOPE"): return
    var f: Dictionary=store.call("t8f_fixture")
    var current: Dictionary=head()
    if not ck(not f.is_empty() and current.get("ok",false) and not current.get("real_player_bound",true) and current.get("master_blocked")==14,"HEAD"): return
    var preview: RefCounted=FPreview.new();var identity: RefCounted=FIdentity.new()
    var setup: Dictionary={"kind":"STAGE93D7F_TEST_PVE_POINTS_V1","tx_id":f["setup_key"],"base_generation":286,"base_token":f["anchor"]}
    var op: Dictionary={}
    if mode=="COMMIT":
        if not ck(current["generation"]==286 and current["token"]==f["anchor"] and same(current["state"],f["initial"]),"V286_EXACT"): return
        if not ck(denied(commit_op(setup)),"NO_LEASE"): return
        if not ck(store.call("acquire"),"LEASE"): return
        var other: RefCounted=FStore.new()
        if not ck(other.call("attach",path) and not other.call("acquire"),"SINGLE_WRITER"): return
        OS.set_environment("JN_O13_T8F_WRITE","0")
        if not ck(denied(commit_op(setup)),"WRITE_DISABLED"): return
        OS.set_environment("JN_O13_T8F_WRITE","1")
        var wrong: Dictionary=setup.duplicate(true);wrong["base_token"]="0".repeat(64)
        if not ck(denied(commit_op(wrong)) and denied(store.call("commit","T8F_WRONG",[setup],286,f["anchor"])),"ANCHOR_AND_KEY"): return
        if not ck(denied(store.call("commit","T8F_RAW",[{"domain":"m_money","delta":99}],286,f["anchor"])) and same(head(),current),"RAW_WRITE_DENIED"): return
        var setup_r: Dictionary=commit_op(setup)
        if not ck(setup_r.get("ok",false) and setup_r.get("published",false) and setup_r["generation"]==287 and same(setup_r["state"],f["prepared"]) and setup_r["event_intents"]==["Event_PVEPoints_Changed"],"SETUP_V287"): return
        var h: Dictionary=head()
        if not ck(h.get("ok",false) and h["generation"]==287 and h["transactions"].has(f["setup_key"]) and h["token"]==setup_r["token"],"SETUP_REPLAY"): return
        var candidate: Dictionary=preview.call("candidate_d",h["state"],f["plan"],f["config"],287,h["token"])
        if not ck(candidate.get("ok",false) and same(candidate["state"],f["expected"]) and candidate["candidate_changed"],"FRESH_CANDIDATE"): return
        var inspected: Dictionary=identity.call("inspect_e",h,f["plan"],f["config"],candidate["receipt"])
        if not ck(inspected.get("ok",false) and inspected.get("transaction_key")==f["key"] and not inspected.get("commit_allowed",true),"IDENTITY_BOUND"): return
        op={"kind":"STAGE93D7F_PRIVATE_SETTLEMENT_V1","tx_id":f["key"],"base_generation":287,"base_token":h["token"],"receipt":candidate["receipt"]}
        wrong=op.duplicate(true);wrong["receipt"]["candidate_sha256"]="a".repeat(64);wrong["receipt"].erase("receipt_sha256");wrong["receipt"]["receipt_sha256"]=preview.call("hash_d",wrong["receipt"])
        if not ck(denied(commit_op(wrong)) and same(head(),h),"REHASHED_TAMPER_ATOMIC"): return
        if not ck(denied(store.call("commit",f["key"],[op],286,f["anchor"])) and same(head(),h),"STALE_COMMIT"): return
        var result: Dictionary=commit_op(op)
        if not ck(result.get("ok",false) and result.get("published",false) and result["generation"]==288 and same(result["state"],f["expected"]),"SETTLEMENT_V288"): return
        if not ck(same(result["event_intents"],f["events"]) and result["transactions"].has(f["key"]),"EVENT_ORDER"): return
        current=head()
        if not ck(current.get("ok",false) and current["token"]==result["token"] and current["transactions"].size()==287,"POST_PUBLISH_REPLAY"): return
    else:
        if not ck(current["generation"]==288 and current["transactions"].size()==287 and same(current["state"],f["expected"]),"DISK_V288"): return
        if not ck(current["transactions"].has(f["key"]) and current["transactions"].has(f["setup_key"]),"PERSISTED_IDS"): return
        op=current["transactions"][f["key"]]["ops"][0]
        if not ck(op["base_token"]==current["transactions"][f["setup_key"]]["token"] and op["receipt"]["identity"]==f["plan"]["identity"],"PERSISTED_BINDING"): return
        OS.set_environment("JN_O13_T8F_WRITE","0")
        if not ck(same(head(),current) and denied(commit_op(op)),"REOPEN_READ_ONLY"): return
        OS.set_environment("JN_O13_T8F_WRITE","1")
        OS.unset_environment("JN_O13_T8F_EXPLICIT_TEST")
        if not ck(not head().get("ok",false),"REOPEN_SCOPE_OFF"): return
        OS.set_environment("JN_O13_T8F_EXPLICIT_TEST","1")
        if not ck(denied(commit_op(op)),"REOPEN_NO_LEASE"): return
        if not ck(store.call("acquire"),"REOPEN_LEASE"): return
    var duplicate: Dictionary=commit_op(op)
    if not ck(duplicate.get("ok",false) and duplicate.get("duplicate",false) and not duplicate.get("published",true) and duplicate["original_generation"]==288 and duplicate["original_token"]==current["token"] and duplicate["event_intents"].is_empty() and same(duplicate["state"],f["expected"]),"DUPLICATE_NO_REWARD"): return
    var conflict: Dictionary=op.duplicate(true);conflict["receipt"]["candidate_sha256"]="b".repeat(64)
    if not ck(commit_op(conflict).get("reason")=="TX_ID_CONFLICT" and same(head(),current),"SAME_ID_CONFLICT"): return
    if not ck(store.call("release") and not store.call("_owns"),"RELEASE"): return
    if not ck(same(head(),current),"FINAL_REPLAY"): return
    var view: Dictionary={"generation":current["generation"],"token":current["token"],"state":current["state"],"settlement":current["transactions"][f["key"]],"setup":current["transactions"][f["setup_key"]],"master_blocked":14,"real_player_bound":false}
    if not ck(witness(OS.get_environment("JN_O13_T8F_WITNESS"),view),"WITNESS"): return
    print("93D7F_PASS mode="+mode+" checks="+str(checks));quit(0)
