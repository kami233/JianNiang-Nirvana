extends SceneTree
const Gate=preload("res://scripts/original_brain/original_offline_profile_gate_stage90db.gd")
var gate: RefCounted
var passed: int=0
var finished: bool=false
func check(ok: bool, tag: String) -> bool:
    if not ok:
        finished=true
        push_error("A12O10DB_CHECK_FAIL "+tag)
        if gate!=null: gate.call("close_profile")
        quit(2)
        return false
    passed+=1
    print("A12O10DB_CHECK_PASS "+tag)
    return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O10DB_CHECK_FAIL WATCHDOG")
            quit(3))
    call_deferred("_run")
func _run() -> void:
    for key in ["JN_O10A_EXPLICIT_TEST","JN_O10B_EXPLICIT_TEST","JN_O10C_EXPLICIT_TEST","JN_O10CA_EXPLICIT_TEST","JN_O10CB_EXPLICIT_TEST","JN_O10DA_EXPLICIT_TEST"]: OS.set_environment(key,"1")
    var base: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    var aid: int=int(OS.get_environment("JN_O10DB_ACCOUNT"))
    var mode: String=OS.get_environment("JN_O10DB_MODE")
    var raw: String=FileAccess.get_file_as_string(base.path_join("PROFILE.json"))
    var approval: Variant=JSON.parse_string(FileAccess.get_file_as_string(base.path_join("APPROVAL.json")))
    var doc: Variant=JSON.parse_string(raw)
    if not check(doc is Dictionary and approval is Dictionary and FileAccess.get_file_as_string(base.path_join("STARTED.sha256"))==raw.sha256_text(),"PERSISTED_APPROVAL_INPUT"): return
    var path: String=base.path_join("JN_A11O9D_o9e_cb_da_"+str(aid))
    var creating: bool=mode in ["COMMIT","PILOT_CREATE"]
    var automated: bool=mode in ["COMMIT","REOPEN"]
    if not check(automated or mode in ["PILOT_CREATE","PILOT_OPEN"],"MODE"): return
    gate=Gate.new()
    OS.unset_environment("JN_O10DB_EXPLICIT_PILOT")
    if not check(not gate.call("validate_profile",raw,approval,aid).get("ok",false),"SCOPE_DENIED"): return
    OS.set_environment("JN_O10DB_EXPLICIT_PILOT","1")
    if not check(not gate.call("validate_profile",raw,{},aid).get("ok",false),"APPROVAL_REQUIRED"): return
    if not check(not gate.call("validate_profile",raw,approval,aid+1).get("ok",false),"WRONG_ACCOUNT_DENIED"): return
    if not check(not gate.call("validate_profile",raw+" ",approval,aid).get("ok",false),"CHANGED_BYTES_DENIED"): return
    var altered: Dictionary=doc.duplicate(true)
    var changed_policy: Dictionary=JSON.parse_string(altered["policy_raw"])
    changed_policy["packet"]["m_money"]=10001
    altered["policy_raw"]=JSON.stringify(changed_policy)
    var altered_raw: String=JSON.stringify(altered)
    var altered_approval: Dictionary=approval.duplicate(true)
    altered_approval["profile_sha256"]=altered_raw.sha256_text()
    if not check(gate.call("validate_profile",altered_raw,altered_approval,aid).get("reason")=="DB_POLICY_TEMPLATE_MISMATCH","REHASHED_ASSETS_DENIED"): return
    var valid: Dictionary=gate.call("validate_profile",raw,approval,aid)
    print("A12O10DB_VALIDATE_WITNESS ",valid.get("reason","OK"))
    if not check(valid.get("ok",false) and valid["packet"]["m_MyId"]==aid and valid["packet"]["m_name"]==doc["name"] and valid["packet"]["m_card_id_creation"]==0,"DYNAMIC_PROFILE_VALID"): return
    if not check(not gate.call("bind_profile",path,raw,approval,aid,not creating).get("ok",false),"WRONG_LIFECYCLE_DENIED"): return
    var opened: Dictionary=gate.call("bind_profile",path,raw,approval,aid,creating)
    print("A12O10DB_BIND_WITNESS ",opened)
    if not check(opened.get("ok",false),"ACCOUNT_BOUND"): return
    var v: Dictionary=gate.call("profile_view")
    var cards: Array=v.get("master",{}).get("cards",[])
    if not check(cards.size()==1 and cards[0]["m_card_id"]==valid["packet"]["m_card_set"]["m_cards"][0]["m_card_id"] and cards[0]["m_card_inst_id"]==1 and v["state"]["packet_context"]["m_name"]==doc["name"] and v["choice_code"]==int(doc["choice_code"]),"SELECTED_CARD_AND_IDENTITY"): return
    if not check(v["state"]["bag"].is_empty() and v["state"]["resources"]["items"].is_empty() and v["state"]["resources"]["chips"].is_empty() and not v["real_player_bound"] and v["master_blocked"]==14,"NO_EXTRA_ASSETS_OR_REAL_OWNER"): return
    var contender: RefCounted=Gate.new()
    if not check(not contender.call("bind_profile",path,raw,approval,aid,false).get("ok",false),"SECOND_WRITER_DENIED"): return
    var ops: Array=[{"domain":"m_money","delta":100}]
    OS.unset_environment("JN_O10DB_AUTOMATED_TEST")
    if not check(not gate.call("submit_profile_test","DB_RESOURCE",ops,v["generation"],v["token"]).get("ok",false),"PILOT_NO_TEST_GRANT"): return
    if automated:
        OS.set_environment("JN_O10DB_AUTOMATED_TEST","1")
        if creating:
            if not check(v["generation"]==1 and v["master"]["money"]==10000,"INITIAL_BALANCE"): return
            var result: Dictionary=gate.call("submit_profile_test","DB_RESOURCE",ops,1,v["token"])
            if not check(result.get("ok",false) and result.get("published",false),"RESOURCE_COMMIT"): return
        else:
            var result: Dictionary=gate.call("submit_profile_test","DB_RESOURCE",ops,1,"historical")
            if not check(result.get("duplicate",false) and not result.get("published",false),"HISTORICAL_ACK"): return
        v=gate.call("profile_view")
        if not check(v["generation"]==2 and v["master"]["money"]==10100 and v["master"]["cards"].size()==1,"LATEST_NO_REGRANT"): return
    else:
        if not check(v["generation"]==1 and v["master"]["money"]==10000,"PILOT_GENESIS_ONLY"): return
    print("A12O10DB_PROFILE_WITNESS ",JSON.stringify({"account_id":aid,"name":doc["name"],"choice_code":doc["choice_code"],"generation":v["generation"],"money":v["master"]["money"],"card_id":cards[0]["m_card_id"],"profile_sha256":raw.sha256_text()}))
    if not check(gate.call("close_profile") and gate.call("profile_view").is_empty(),"RELEASE"): return
    finished=true
    print("A12O10DB_PASS mode=",mode," checks=",passed," master_blocked=14")
    quit(0)
