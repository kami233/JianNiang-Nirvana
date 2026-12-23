extends SceneTree
const Bridge=preload("res://scripts/original_brain/original_battle_report_candidate_stage93d7k2.gd")
const Ordered=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
const Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
var checks: int=0
func _initialize() -> void:
    create_timer(600.0,true,false,true).timeout.connect(func():quit(3));call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7K2_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7K2_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool:
    return Store.new().call("_same",a,b)
func fenced(r: Dictionary) -> bool:
    return not r.get("published",true) and not r.get("settlement_authorized",true) and not r.get("commit_allowed",true) and not r.get("complete_settlement",true) and r.get("event_intents",[1]).is_empty()
func blocked(r: Dictionary,reason: String) -> bool:
    return not r.get("ok",false) and r.get("reason")==reason and not r.has("state") and not r.has("receipt") and fenced(r)
func shapes(p: Dictionary) -> Array:
    var rows: Array=[]
    for r in p["intents"]:
        var v: Dictionary=r.duplicate(true);v.erase("intent_id");rows.append(v)
    return rows
func _run() -> void:
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8K1_INPUT")))
    var expected: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8K2_EXPECTED")))
    if not ck(f is Dictionary and expected is Dictionary,"INPUT"):return
    var b: RefCounted=Bridge.new()
    OS.set_environment("JN_O13_T8K2_EXPLICIT_TEST","0")
    if not ck(blocked(b.call("open_k2"),"READ_SCOPE"),"DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8K2_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(blocked(b.call("open_k2"),"READ_SCOPE"),"WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0")
    var path: String=OS.get_environment("JN_O13_T8K2_CONFIG");OS.set_environment("JN_O13_T8K2_CONFIG",OS.get_environment("JN_O13_T8K1_INPUT"))
    if not ck(blocked(b.call("open_k2"),"CONFIG_HASH"),"CONFIG_FENCE"):return
    OS.set_environment("JN_O13_T8K2_CONFIG",path)
    var opened: Dictionary=b.call("open_k2")
    if not ck(opened.get("ok",false) and opened["generation"]==287 and opened["token"]==f["token_287"],"ACTUAL_HEAD"):return
    var pvc: Dictionary=f["cases"]["PVC_WIN"];var pve: Dictionary=f["cases"]["PVE_WIN"];var pvp: Dictionary=f["cases"]["PVP_BOX"]
    var r1: Dictionary=b.call("candidate_k2","PVC_WIN",pvc["packet"],pvc["raw"])
    var r2: Dictionary=b.call("candidate_k2","PVE_WIN",pve["packet"],pve["raw"])
    var r3: Dictionary=b.call("candidate_k2","PVP_BOX",pvp["packet"],pvp["raw"])
    if not r2.get("ok",false):print("K2_REASON "+str(r2))
    if not ck(blocked(r1,"OPENING_ENERGY_ADMISSION"),"PVC_NO_FUEL"):return
    if not ck(blocked(r3,"OPENING_PVP_POINTS"),"PVP_NO_POINTS"):return
    if not ck(r2.get("ok",false) and fenced(r2),"PVE_ACTUAL_HEAD_CANDIDATE"):return
    if not ck(same(shapes(r1["plan"]),expected["plans"]["PVC_WIN"]),"PVC_SOURCE_ORDER"):return
    if not ck(same(shapes(r2["plan"]),expected["plans"]["PVE_WIN"]),"PVE_SOURCE_ORDER"):return
    if not ck(same(shapes(r3["plan"]),expected["plans"]["PVP_BOX"]),"PVP_SOURCE_ORDER"):return
    if not ck(r2["plan"]["report_sha256"]==pve["raw_sha256"] and r2["receipt"]["raw_sha256"]==pve["raw_sha256"] and same(r2["receipt"]["packet"],pve["packet"]),"RAW_REQUEST_BINDING"):return
    if not ck(same(r2["state"],expected["pve_state"]),"PVE_FULL_STATE"):return
    var receipt: Dictionary=r2["receipt"];var inner: Dictionary=receipt["ordered_receipt"];var d: RefCounted=Ordered.new()
    if not ck(inner["base_generation"]==287 and inner["base_token"]==f["token_287"] and inner["plan_sha256"]==d.call("hash_d",r2["plan"]) and inner["candidate_sha256"]==d.call("hash_d",r2["state"]),"ORDERED_RECEIPT_ANCHOR"):return
    var events: Array=[]
    for step in inner["steps"]:events.append_array(step["event_intents"])
    if not ck(same(events,expected["pve_events"]),"PVE_EVENT_ORDER"):return
    if not ck(r2["state"]["packet_context"]["m_exp"]==0 and r2["state"]["packet_context"]["m_exploit"]==0 and not r2["state"]["resources"]["items"].has("6076"),"NO_V288_SYNTHETIC_REWARD"):return
    if not ck(receipt["card_sync_pending"] and receipt["card_sync_code"]==9003090 and not receipt["leader_postbattle_bound"] and receipt["hp_rows"].size()==2 and receipt["hp_rows"][0]["instance_id"]==902 and receipt["hp_rows"][1]["instance_id"]==904 and receipt["hp_rows"][0]["m_resultHP"]==2700 and receipt["hp_rows"][1]["m_resultHP"]==547,"HP_SYNC_PENDING"):return
    if not ck(same(receipt["members"],f["members"]) and receipt["transaction_key"]==expected["pve_key"] and receipt["transaction_key"]!=f["historical_key"] and not receipt["trusted_identity"] and not receipt["commit_allowed"],"IDENTITY_NOT_HISTORIC"):return
    if not ck(b.call("verify_k2","PVE_WIN",pve["packet"],pve["raw"],receipt),"RECEIPT_RECOMPUTE"):return
    var forged: Dictionary=receipt.duplicate(true);forged["hp_rows"][0]["m_resultHP"]=1;forged.erase("receipt_sha256");forged["receipt_sha256"]=d.call("hash_d",forged)
    if not ck(not b.call("verify_k2","PVE_WIN",pve["packet"],pve["raw"],forged),"REHASHED_HP_TAMPER"):return
    if not ck(blocked(b.call("candidate_k2","PVE_WIN",pve["packet"],pvc["raw"]),"RAW_BINDING"),"REPORT_SWAP_FENCE"):return
    var wrong: Dictionary=pve["packet"].duplicate(true);wrong["m_form_idx"]=8
    if not ck(blocked(b.call("candidate_k2","PVE_WIN",wrong,pve["raw"]),"REQUEST_BINDING"),"REQUEST_SWAP_FENCE"):return
    if not ck(blocked(b.call("candidate_k2","UNBOUND",pve["packet"],pve["raw"]),"TEST_IDENTITY"),"IDENTITY_FENCE"):return
    var a: Dictionary=b.call("diagnostic_k2","PVC_WIN",pvc["packet"],pvc["raw"])
    var c: Dictionary=b.call("diagnostic_k2","PVP_BOX",pvp["packet"],pvp["raw"])
    if not a.get("ok",false) or not c.get("ok",false):print("K2_DIAGNOSTIC "+str([a,c]))
    if not ck(same(a,expected["diagnostics"]["PVC_WIN"]),"PVC_DETACHED_ARITHMETIC"):return
    if not ck(same(c,expected["diagnostics"]["PVP_BOX"]),"PVP_DETACHED_ARITHMETIC"):return
    if not ck(c["resources"]["items"]["8001"]==18 and c["resources"]["items"]["6076"]==3 and c["resources"]["chips"]["655101001"]==5,"BOX_HIT_ONLY"):return
    if not ck(fenced(a) and fenced(c) and not a["ledger_anchor"] and not c["ledger_anchor"] and not a.has("receipt") and not c.has("receipt"),"DIAGNOSTIC_NOT_RECEIPT"):return
    var again: Dictionary=b.call("candidate_k2","PVE_WIN",pve["packet"],pve["raw"])
    if not ck(same(again,r2),"DETERMINISTIC"):return
    again["state"]["resources"]["m_money"]=0;again["receipt"]["members"][0]["hp"]=0
    if not ck(same(b.call("candidate_k2","PVE_WIN",pve["packet"],pve["raw"]),r2),"DETACHED_RESULT"):return
    if not ck(b.call("unchanged_k2"),"NO_LEDGER_MUTATION"):return
    OS.set_environment("JN_O13_T8K2_EXPLICIT_TEST","0")
    if not ck(blocked(b.call("candidate_k2","PVE_WIN",pve["packet"],pve["raw"]),"READ_SCOPE"),"CLOSED_SCOPE"):return
    var file: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8K2_WITNESS"),FileAccess.WRITE)
    if not ck(file!=null,"WITNESS"):return
    file.store_string(JSON.stringify({"PVC_WIN":r1,"PVE_WIN":r2,"PVP_BOX":r3,"diagnostics":{"PVC_WIN":a,"PVP_BOX":c}}));file.close()
    print("93D7K2_PASS checks="+str(checks));quit(0)
