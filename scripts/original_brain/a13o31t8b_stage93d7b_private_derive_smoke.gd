extends SceneTree
const Preview=preload("res://scripts/original_brain/original_battle_settlement_preview_stage93d7b.gd")
const Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
var passed: int=0
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D7B_CHECK_FAIL "+tag)
        quit(2)
        return false
    passed+=1
    print("93D7B_CHECK_PASS "+tag)
    return true
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var input: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8B_INPUT")))
    if not ck(input is Dictionary,"INPUT"): return
    var state: Dictionary=input["state"]
    var store: RefCounted=Store.new()
    var preview: RefCounted=Preview.new()
    var raw: Dictionary=state.duplicate(true)
    if not ck(store.call("valid_state",state),"V286_VALID"): return
    if not ck(int(state["packet_context"]["m_MyId"])==123 and int(state["resources"]["m_money"])==1742,"V286_ANCHOR"): return
    var witness: Dictionary={}
    var plans: Dictionary=input["plans"]
    OS.unset_environment("JN_O13_T8B_EXPLICIT_TEST")
    if not ck(not preview.call("preview_b",state,plans["PVC_WIN_SOURCE_BRANCH"]).get("ok",false),"SCOPE_FENCE"): return
    OS.set_environment("JN_O13_T8B_EXPLICIT_TEST","1")
    for name in plans:
        var p: Dictionary=plans[name]
        var r: Dictionary=preview.call("preview_b",state,p)
        if not ck(r.get("ok",false),name+"_DERIVE"): return
        if not ck(not r["published"] and not r["settlement_authorized"] and not r["complete_settlement"] and store.call("_same",state,raw),name+"_READ_ONLY"): return
        var accounted: int=0
        for phase in Preview.PHASES:
            accounted+=r["phases"][phase]["routed"].size()+r["phases"][phase]["held"].size()
        if not ck(accounted==p["intents"].size(),name+"_ACCOUNTED"): return
        if not ck(store.call("valid_state",r["state"]),name+"_VALID"): return
        var rerun: Dictionary=preview.call("preview_b",state,p)
        if not ck(store.call("_same",r,rerun),name+"_DETERMINISTIC"): return
        witness[name]={"resources":r["state"]["resources"],"phases":r["phases"],"published":false,"complete_settlement":false}
    var pve: Dictionary=witness["PVE_WIN"]
    if not ck(pve["phases"]["SETTLING"]["after"]["items"].get("6076",0)==12 and pve["phases"]["LAST_HIT"]["after"]["items"].get("6076",0)==15,"PVE_PHASES"): return
    var mix: Dictionary=witness["RESOURCE_MIX"]
    if not ck(mix["resources"]["m_money"]==1905 and mix["resources"]["m_gold"]==13 and mix["resources"]["items"]["8001"]==18 and mix["resources"]["chips"]["655101001"]==5,"RESOURCE_TOTALS"): return
    var acq: Array=witness["INSTANCE_PREFLIGHT"]["phases"]["SETTLING"]["acquisitions"]
    if not ck(acq.size()==4 and acq[0]["candidate"].get("ok",false) and acq[1]["candidate"].get("ok",false) and acq[2]["candidate"].get("reason")=="A3_CARD_DUPLICATE_INSTANCE" and acq[3]["candidate"].get("reason")=="A3_GEAR_DUPLICATE_INSTANCE","INSTANCE_PREFLIGHT"): return
    var bad: Dictionary=plans["RESOURCE_MIX"].duplicate(true)
    bad["intents"].append(bad["intents"][0].duplicate(true))
    if not ck(not preview.call("preview_b",state,bad).get("ok",false),"DUPLICATE_INTENT"): return
    bad=plans["RESOURCE_MIX"].duplicate(true)
    bad["blockers"].append("REPLAY_OR_SKIP_NO_PUBLISH")
    if not ck(not preview.call("preview_b",state,bad).get("ok",false),"REPLAY_FENCE"): return
    bad=plans["RESOURCE_MIX"].duplicate(true)
    bad["publishable"]=true
    if not ck(not preview.call("preview_b",state,bad).get("ok",false),"PUBLISH_FENCE"): return
    var over: Dictionary=store.call("_derive",state,[{"domain":"m_money","delta":1},{"domain":"m_gold","delta":-2}])
    if not ck(not over.get("ok",false) and store.call("_same",state,raw),"ATOMIC_OVERDRAW"): return
    over=store.call("_derive",state,[{"domain":"m_money","delta":2147483647}])
    if not ck(not over.get("ok",false) and store.call("_same",state,raw),"ATOMIC_OVERFLOW"): return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8B_WITNESS"),FileAccess.WRITE)
    if not ck(f!=null,"WITNESS_OPEN"): return
    f.store_string(JSON.stringify(witness,"\t",true,true)); f.close()
    print("93D7B_PASS checks=",passed)
    quit(0)
