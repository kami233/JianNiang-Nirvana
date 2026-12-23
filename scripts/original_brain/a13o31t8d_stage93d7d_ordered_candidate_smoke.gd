extends SceneTree
const T8DPreview=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
const T8DStore=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
var checks: int=0
func ck(ok: bool,tag: String) -> bool:
    if not ok: push_error("93D7D_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7D_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func(): quit(3))
    call_deferred("_run")
func clean_failure(r: Dictionary) -> bool:
    return not r.get("ok",true) and not r.has("state") and not r.has("receipt") and not r.has("event_intents") and not r.get("published",true) and not r.get("settlement_authorized",true)
func _run() -> void:
    var input: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8D_INPUT")))
    if not ck(input is Dictionary and input.get("cases") is Array and input["cases"].size()==38,"INPUT"): return
    var store: RefCounted=T8DStore.new();var preview: RefCounted=T8DPreview.new()
    var config: Dictionary=input["config"];var token: String=input["token"];var generation: int=int(input["generation"]);var cases: Array=input["cases"]
    var selected: Dictionary={};var witness: Dictionary={};var successes: int=0;var failures: int=0
    for c in cases:
        if c["tag"]=="LEVELUP_BEFORE_COST": selected=c
    if not ck(not selected.is_empty() and generation==286 and token.length()==64,"ANCHOR"): return
    OS.unset_environment("JN_O13_T8D_EXPLICIT_TEST")
    if not ck(clean_failure(preview.call("candidate_d",selected["state"],selected["plan"],config,generation,token)),"EXPLICIT_SCOPE"): return
    OS.set_environment("JN_O13_T8D_EXPLICIT_TEST","1")
    for c in cases:
        var state: Dictionary=c["state"];var plan: Dictionary=c["plan"];var before: Dictionary=state.duplicate(true);var plan_before: Dictionary=plan.duplicate(true);var cfg_before: Dictionary=config.duplicate(true)
        var result: Dictionary=preview.call("candidate_d",state,plan,config,generation,token)
        var ok: bool=store.call("_same",state,before) and store.call("_same",plan,plan_before) and store.call("_same",config,cfg_before)
        if c["expected"]!=null:
            successes+=1
            ok=ok and result.get("ok",false) and not result.get("published",true) and not result.get("settlement_authorized",true) and not result.get("complete_settlement",true) and result.get("master_blocked",0)==14 and store.call("valid_state",result.get("state")) and store.call("_same",result.get("state"),c["expected"])
            if ok:
                var receipt: Dictionary=result["receipt"]
                var chain: String=preview.call("hash_d",state);var events: Array=[];var steps: Array=receipt["steps"]
                ok=steps.size()==plan["intents"].size() and receipt["base_state_sha256"]==chain and receipt["plan_sha256"]==preview.call("hash_d",plan) and receipt["config_sha256"]==preview.call("hash_d",config) and not receipt["commit_allowed"] and not receipt["trusted_identity"] and receipt["kind"]=="BATTLE_CANDIDATE_PREFLIGHT_ONLY_V1"
                if ok:
                    for i in range(steps.size()):
                        var step: Dictionary=steps[i];var raw: Dictionary=plan["intents"][i]
                        ok=ok and step["id"]==raw["intent_id"] and step["phase"]==raw["phase"] and step["operation"]==raw["operation"] and step["before"]==chain
                        chain=step["after"];events.append_array(step["event_intents"])
                ok=ok and chain==receipt["candidate_sha256"] and chain==preview.call("hash_d",result["state"]) and store.call("_same",events,c["events"]) and result["candidate_changed"]==(not bool(store.call("_same",state,result["state"]))) and preview.call("verify_receipt_d",state,plan,config,generation,token,receipt)
        else:
            failures+=1
            ok=ok and clean_failure(result) and result.get("reason")==c["reason"] and result.get("failed_index")==c["failed_index"]
            var prefix: Array=[]
            for i in range(maxi(0,int(c["failed_index"]))): prefix.append(plan["intents"][i]["intent_id"])
            ok=ok and store.call("_same",result.get("completed_intent_ids"),prefix)
        if not ok: print("93D7D_DIFF "+str(c["tag"])+" GOT="+JSON.stringify(result)+" EXPECTED="+JSON.stringify(c))
        if not ck(ok,"CASE_"+str(c["tag"])): return
        witness[c["tag"]]=result
    if not ck(successes==8 and failures==30,"CASE_COUNTS"): return
    var state: Dictionary=selected["state"];var plan: Dictionary=selected["plan"];var result: Dictionary=witness["LEVELUP_BEFORE_COST"];var receipt: Dictionary=result["receipt"]
    if not ck(store.call("_same",preview.call("candidate_d",state,plan,config,generation,token),result),"DETERMINISTIC"): return
    if not ck(not preview.call("verify_receipt_d",state,plan,config,generation+1,token,receipt) and not preview.call("verify_receipt_d",state,plan,config,generation,"a".repeat(64),receipt),"STALE_ANCHOR"): return
    var changed: Dictionary=state.duplicate(true);changed["resources"]["m_money"]+=1
    if not ck(not preview.call("verify_receipt_d",changed,plan,config,generation,token,receipt),"BASE_STATE_BINDING"): return
    var tampered: Dictionary=receipt.duplicate(true);tampered["candidate_sha256"]="a".repeat(64);tampered.erase("receipt_sha256");tampered["receipt_sha256"]=preview.call("hash_d",tampered)
    if not ck(not preview.call("verify_receipt_d",state,plan,config,generation,token,tampered),"REHASHED_RECEIPT_TAMPER"): return
    tampered=receipt.duplicate(true);tampered["steps"].reverse()
    if not ck(not preview.call("verify_receipt_d",state,plan,config,generation,token,tampered),"STEP_ORDER_BINDING"): return
    var plan2: Dictionary=plan.duplicate(true);plan2["intents"][1]["requested_delta"]=14
    if not ck(not preview.call("verify_receipt_d",state,plan2,config,generation,token,receipt),"PLAN_BINDING"): return
    var config2: Dictionary=config.duplicate(true);config2["scenes"]["NormalScenes"]["0"][0]["energy"]=5
    if not ck(not preview.call("verify_receipt_d",state,plan,config2,generation,token,receipt),"CONFIG_BINDING"): return
    plan2=plan.duplicate(true);plan2["intents"].append(plan2["intents"][0].duplicate(true))
    var r: Dictionary=preview.call("candidate_d",state,plan2,config,generation,token)
    if not ck(clean_failure(r) and r["reason"]=="INTENT_ID" and r["completed_intent_ids"].is_empty(),"DUPLICATE_INTENT_FENCE"): return
    var pve: Dictionary={}
    for c in cases:
        if c["tag"]=="PVE_FOUR_PHASES": pve=c
    plan2=pve["plan"].duplicate(true);plan2["intents"].reverse();r=preview.call("candidate_d",pve["state"],plan2,config,generation,token)
    if not ck(clean_failure(r) and r["reason"]=="PHASE_ORDER","PHASE_ORDER_FENCE"): return
    plan2=plan.duplicate(true);plan2["blockers"].append("REPLAY_OR_SKIP_NO_PUBLISH");r=preview.call("candidate_d",state,plan2,config,generation,token)
    if not ck(clean_failure(r) and r["reason"]=="REPLAY_OR_SKIP","REPLAY_SKIP_FENCE"): return
    plan2=plan.duplicate(true);plan2["publishable"]=true;r=preview.call("candidate_d",state,plan2,config,generation,token)
    if not ck(clean_failure(r) and r["reason"]=="SCOPE_OR_STATE","PUBLISH_FENCE"): return
    plan2=plan.duplicate(true);plan2["intents"][5]["sceneid"]=1;r=preview.call("candidate_d",state,plan2,config,generation,token)
    if not ck(clean_failure(r) and r["reason"]=="SCENE_BINDING","SCENE_BINDING_FENCE"): return
    # A receipt is deliberately not a Store operation, even on the exact V286-shaped fixture.
    var rejected: Dictionary=store.call("_derive",state,[receipt])
    if not ck(not rejected.get("ok",true) and not rejected.get("published",true) and store.call("_same",state,selected["state"]),"STORE_RECEIPT_NOT_REGISTERED"): return
    var detached: Dictionary=preview.call("candidate_d",state,plan,config,generation,token);detached["state"]["resources"]["m_money"]=0
    if not ck(store.call("_same",preview.call("candidate_d",state,plan,config,generation,token),result),"DETACHED_CANDIDATE"): return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8D_WITNESS"),FileAccess.WRITE)
    if not ck(f!=null,"WITNESS_OPEN"): return
    f.store_string(JSON.stringify(witness,"",true,true));f.close()
    print("93D7D_PASS checks="+str(checks));quit(0)
