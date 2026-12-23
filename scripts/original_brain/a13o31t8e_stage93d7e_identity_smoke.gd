extends SceneTree
const EStore=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const EIdentity=preload("res://scripts/original_brain/original_battle_identity_preflight_stage93d7e.gd")
const EPreview=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
var checks: int=0
func ck(ok: bool,tag: String) -> bool:
    if not ok: push_error("93D7E_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7E_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(300.0,true,false,true).timeout.connect(func():quit(3))
    call_deferred("_run")
func _run() -> void:
    var input: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8E_INPUT")))
    if not ck(input is Dictionary,"INPUT"): return
    var store: RefCounted=EStore.new();var preview: RefCounted=EPreview.new();var owner: RefCounted=EIdentity.new()
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not ck(store.call("attach",path),"ATTACH_PRIVATE"): return
    var head: Dictionary=store.call("load_latest")
    if not ck(head.get("ok",false) and head.get("generation")==286 and head.get("token")==input["token"] and store.call("_same",head.get("state"),input["state"]) and head.get("transactions",{}).size()==285 and not head.get("published",true),"SEMANTIC_REPLAY_V286"): return
    var c: Dictionary=input["case"];var plan: Dictionary=c["plan"];var cfg: Dictionary=input["config"];var receipt: Dictionary=input["receipt"]
    var before: Dictionary=head.duplicate(true)
    OS.unset_environment("JN_O13_T8E_EXPLICIT_TEST")
    if not ck(owner.call("inspect_e",head,plan,cfg,receipt).get("reason")=="EXPLICIT_SCOPE","SCOPE_FENCE"): return
    OS.set_environment("JN_O13_T8E_EXPLICIT_TEST","1")
    var r: Dictionary=owner.call("inspect_e",head,plan,cfg,receipt)
    if not ck(r.get("ok",false) and not r.get("commit_allowed",true) and not r.get("trusted_identity",true) and not r.get("published",true) and not r.get("candidate_changed",true),"REAL_HEAD_NOOP_PREFLIGHT"): return
    var key: String=r["transaction_key"]
    if not ck(key==input["key"] and store.call("_tx_valid",key) and not head["transactions"].has(key),"STABLE_TRANSACTION_KEY"): return
    if not ck(owner.call("key_e",124,plan["identity"]).is_empty() and owner.call("key_e",123,"123:TEST_../x").is_empty() and owner.call("key_e",123,"123:TEST_OTHER")!=key,"IDENTITY_NAMESPACE"): return
    var modified: Dictionary=plan.duplicate(true);modified["report_sha256"]="a".repeat(64)
    if not ck(owner.call("key_e",123,modified["identity"])==key and owner.call("inspect_e",head,modified,cfg,receipt).get("reason")=="RECEIPT_HEAD_MISMATCH","CONTENT_NOT_IDENTITY"): return
    var changed: Dictionary=head.duplicate(true);changed["generation"]=287
    if not ck(owner.call("inspect_e",changed,plan,cfg,receipt).get("reason")=="RECEIPT_HEAD_MISMATCH","STALE_GENERATION"): return
    changed=head.duplicate(true);changed["token"]="b".repeat(64)
    if not ck(owner.call("inspect_e",changed,plan,cfg,receipt).get("reason")=="RECEIPT_HEAD_MISMATCH","STALE_TOKEN"): return
    changed=head.duplicate(true);changed["transactions"][key]={"ops":[],"generation":286,"token":head["token"]}
    if not ck(owner.call("inspect_e",changed,plan,cfg,receipt).get("reason")=="IDENTITY_ALREADY_PRESENT_UNREGISTERED","EXISTING_KEY_FENCE"): return
    var tampered: Dictionary=receipt.duplicate(true);tampered["candidate_sha256"]="c".repeat(64);tampered.erase("receipt_sha256");tampered["receipt_sha256"]=preview.call("hash_d",tampered)
    if not ck(owner.call("inspect_e",head,plan,cfg,tampered).get("reason")=="RECEIPT_HEAD_MISMATCH","REHASHED_TAMPER"): return
    var funded: Dictionary=input["funded"]
    if not ck(owner.call("inspect_e",head,funded["plan"],cfg,input["funded_receipt"]).get("reason")=="RECEIPT_HEAD_MISMATCH","SYNTHETIC_STATE_NOT_LIVE_HEAD"): return
    if not ck(not store.call("commit",key,[receipt],286,head["token"]).get("ok",true),"UNLEASED_COMMIT_DENIED"): return
    if not ck(not store.call("_derive",head["state"],[receipt]).get("ok",true),"UNREGISTERED_OP_DENIED"): return
    if not ck(store.call("_same",head,before),"HEAD_UNCHANGED"): return
    var reopened: Dictionary=store.call("load_latest")
    if not ck(store.call("_same",reopened,before),"REOPEN_UNCHANGED"): return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8E_WITNESS"),FileAccess.WRITE)
    if not ck(f!=null,"WITNESS_OPEN"): return
    f.store_string(JSON.stringify(r));f.close()
    print("93D7E_PASS checks="+str(checks));quit(0)
