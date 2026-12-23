extends SceneTree
const Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const Bridge=preload("res://scripts/original_brain/original_battle_card_sync_candidate_stage93d7k3.gd")
const Ordered=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
var store: RefCounted
var checks: int=0
func _initialize() -> void:
    create_timer(600.0,true,false,true).timeout.connect(func():quit(3));call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D7K4_CHECK_FAIL "+tag)
        if store!=null and store.call("_owns"):store.call("release")
        quit(2);return false
    checks+=1;print("93D7K4_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool:return store.call("_same",a,b)
func head() -> Dictionary:return store.call("load_latest")
func submit(op: Dictionary) -> Dictionary:return store.call("commit",op["tx_id"],[op],int(op["base_generation"]),op["base_token"])
func denied(r: Dictionary) -> bool:return not r.get("ok",false) and not r.get("published",false) and not r.has("state")
func card(state: Dictionary,iid: int) -> Dictionary:
    for c in state["cards"]:
        if int(c["m_card_inst_id"])==iid:return c
    return {}
func output(v: Dictionary) -> bool:
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8K4_WITNESS"),FileAccess.WRITE)
    if f==null:return false
    f.store_string(JSON.stringify(v,"",true,true));f.close();return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_T8K4_MODE")
    if not ck(mode in ["COMMIT","REOPEN","TAMPER"],"MODE"):return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    store=Store.new()
    if not ck(store.call("attach",path) and store.call("t8k4_scope"),"ATTACH_SCOPE"):return
    var f: Dictionary=store.call("t8k4_fixture")
    if not ck(not f.is_empty() and f["receipt"]["transaction_key"]!=f["historical_key"],"FIXTURE"):return
    var key: String=f["receipt"]["transaction_key"]
    var current: Dictionary=head()
    if mode=="TAMPER":
        if not ck(denied(current) and current.get("reason")==OS.get_environment("JN_O13_T8K4_EXPECT_DENY"),"DISK_TAMPER_FENCE"):return
        if not ck(not store.call("_owns") and output(current),"TAMPER_WITNESS"):return
        print("93D7K4_PASS mode="+mode+" checks="+str(checks));quit(0);return
    if not ck(current.get("ok",false) and current.get("master_blocked")==14 and not current.get("real_player_bound",true) and current.get("orphans")==0,"HEAD"):return
    var op: Dictionary={"kind":"STAGE93D7K4_PRIVATE_COMBINED_V1","tx_id":key,"base_generation":287,"base_token":f["base_token"],"request":f["request"],"raw_report":f["raw_report"],"receipt":f["receipt"],"event_policy":f["event_policy"]}
    if mode=="COMMIT":
        if not ck(current["generation"]==287 and current["token"]==f["base_token"] and same(current["state"],f["initial"]) and not current["transactions"].has(key) and not current["transactions"].has(f["historical_key"]),"V287_EXACT"):return
        var b: RefCounted=Bridge.new()
        if not ck(b.call("open_k3").get("ok",false),"FRESH_BINDING_OPEN"):return
        var fresh: Dictionary=b.call("candidate_k3","PVE_WIN",op["request"],op["raw_report"],f["notification"])
        var fresh_ok: bool=fresh.get("ok",false)
        var receipt_ok: bool=fresh_ok and same(fresh.get("receipt"),op["receipt"])
        var state_ok: bool=fresh_ok and same(fresh.get("state"),f["expected"])
        var unchanged: bool=b.call("unchanged_k3")
        var typed_binding: Dictionary=store.call("t8k4_typed_binding",f)
        var typed_hash: String=Ordered.new().call("hash_d",typed_binding)
        var typed_ok: bool=typed_hash==f["receipt"]["reward_receipt"]["binding_sha256"]
        if not (fresh_ok and receipt_ok and state_ok and unchanged and typed_ok):
            var diag: Dictionary={"fresh_ok":fresh_ok,"reason":fresh.get("reason",""),"receipt_equal":receipt_ok,"state_equal":state_ok,"ledger_unchanged":unchanged,"typed_binding_hash":typed_hash,"expected_binding_hash":f["receipt"]["reward_receipt"]["binding_sha256"],"fresh_receipt":fresh.get("receipt",{}),"fixture_receipt":op["receipt"]}
            print("93D7K4_DETAIL FRESH "+JSON.stringify(diag,"",true,true))
        if not ck(fresh_ok and receipt_ok and state_ok and unchanged and typed_ok,"FRESH_JOINT_RECEIPT"):return
        if not ck(denied(submit(op)),"NO_LEASE"):return
        if not ck(store.call("acquire"),"LEASE"):return
        var other: RefCounted=Store.new()
        if not ck(other.call("attach",path) and not other.call("acquire"),"SINGLE_WRITER"):return
        OS.set_environment("JN_O13_T8K4_WRITE","0")
        if not ck(submit(op).get("reason")=="T8K4_WRITE_SCOPE","WRITE_OFF"):return
        OS.set_environment("JN_O13_T8K4_WRITE","1");OS.set_environment("JN_O13_T8K4_EXPLICIT_TEST","0")
        if not ck(submit(op).get("reason")=="T8K4_WRITE_SCOPE","SCOPE_OFF"):return
        OS.set_environment("JN_O13_T8K4_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8F_WRITE","1")
        if not ck(submit(op).get("reason")=="T8K4_WRITE_SCOPE","OLD_WRITER_OFF"):return
        OS.set_environment("JN_O13_T8F_WRITE","0")
        var old: Dictionary={"kind":"STAGE93D7F_PRIVATE_SETTLEMENT_V1","tx_id":f["historical_key"],"base_generation":287,"base_token":f["base_token"],"receipt":{}}
        if not ck(submit(old).get("reason")=="T8K4_WRITE_SCOPE" and store.call("commit","T8K4_RAW",[{"domain":"m_money","delta":99}],287,f["base_token"]).get("reason")=="T8K4_WRITE_SCOPE","NO_ALTERNATE_WRITE"):return
        var wrong: Dictionary=op.duplicate(true);wrong["base_token"]="0".repeat(64)
        if not ck(denied(submit(wrong)) and denied(store.call("commit","WRONG_KEY",[op],287,f["base_token"])) and denied(store.call("commit",key,[op],286,f["base_token"])),"KEY_AND_ANCHOR"):return
        wrong=op.duplicate(true);wrong["raw_report"]+="0"
        if not ck(submit(wrong).get("reason")=="T8K4_RAW_BINDING","RAW_REPORT_TAMPER"):return
        wrong=op.duplicate(true);wrong["request"]["m_form_idx"]=1
        if not ck(submit(wrong).get("reason")=="T8K4_RAW_BINDING","REQUEST_TAMPER"):return
        wrong=op.duplicate(true);var d: RefCounted=Ordered.new();wrong["receipt"]["notification"]["rows"][1][1]=2699;wrong["receipt"]["notification_sha256"]=d.call("hash_d",wrong["receipt"]["notification"]);wrong["receipt"].erase("receipt_sha256");wrong["receipt"]["receipt_sha256"]=d.call("hash_d",wrong["receipt"])
        if not ck(submit(wrong).get("reason")=="T8K4_RECEIPT_BINDING" and same(head(),current),"REHASHED_SYNC_ATOMIC"):return
        var result: Dictionary=submit(op)
        if not result.get("ok",false): print("93D7K4_DETAIL COMMIT "+JSON.stringify(result,"",true,true))
        if not ck(result.get("ok",false) and result.get("published",false) and result["generation"]==288 and result["token"]!=f["historical_v288_token"],"COMBINED_V288"):return
        if not ck(same(result["state"],f["expected"]) and card(result["state"],902)["m_NowHp"]==2700 and card(result["state"],904)["m_NowHp"]==547,"FULL_STATE_ATOMIC"):return
        if not ck(same(result["event_intents"],f["events"]) and not op["receipt"]["cross_stream_order_certified"],"LOCAL_EVENT_POLICY"):return
        current=head()
        if not ck(current.get("ok",false) and current["token"]==result["token"] and same(current["state"],result["state"]),"POST_PUBLISH_REPLAY"):return
    else:
        if not ck(current["generation"]==288 and current["token"]!=f["historical_v288_token"] and same(current["state"],f["expected"]),"DISK_V288"):return
        OS.set_environment("JN_O13_T8K4_WRITE","0")
        if not ck(same(head(),current) and denied(submit(op)),"REOPEN_READ_ONLY"):return
        OS.set_environment("JN_O13_T8K4_EXPLICIT_TEST","0")
        if not ck(denied(head()),"REOPEN_SCOPE_OFF"):return
        OS.set_environment("JN_O13_T8K4_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8K4_WRITE","1")
        if not ck(denied(submit(op)),"REOPEN_NO_LEASE"):return
        if not ck(store.call("acquire"),"REOPEN_LEASE"):return
    if not ck(current["transactions"].size()==287 and current["transactions"].has(key) and not current["transactions"].has(f["historical_key"]) and same(current["transactions"][key]["ops"],[op]),"PERSISTED_RAW_RECEIPT"):return
    if not ck(card(current["state"],902)["m_NowDamagedState"]==3 and card(current["state"],904)["m_NowDamagedState"]==1 and card(current["state"],902)["m_NowMaxHp"]==4000 and card(current["state"],904)["m_NowMaxHp"]==601,"DAMAGE_PERSISTED"):return
    var duplicate: Dictionary=submit(op)
    if not ck(duplicate.get("ok",false) and duplicate.get("duplicate",false) and not duplicate.get("published",true) and duplicate["original_generation"]==288 and duplicate["original_token"]==current["token"] and duplicate["event_intents"].is_empty() and same(duplicate["state"],f["expected"]),"DUPLICATE_NO_REWARD_OR_DAMAGE"):return
    var conflict: Dictionary=op.duplicate(true);conflict["receipt"]["notification"]["rows"][1][2]=2
    if not ck(submit(conflict).get("reason")=="TX_ID_CONFLICT" and same(head(),current),"SAME_ID_CONFLICT"):return
    if not ck(store.call("release") and not store.call("_owns"),"RELEASE"):return
    if not ck(same(head(),current),"FINAL_REPLAY"):return
    if not ck(output({"generation":current["generation"],"token":current["token"],"state":current["state"],"transaction":current["transactions"][key],"master_blocked":14,"real_player_bound":false,"event_policy":f["event_policy"]}),"WITNESS"):return
    print("93D7K4_PASS mode="+mode+" checks="+str(checks));quit(0)
