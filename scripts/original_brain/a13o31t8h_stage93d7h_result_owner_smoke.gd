extends SceneTree
const BridgeH=preload("res://scripts/original_brain/original_battle_result_owner_preflight_stage93d7h.gd")
var count: int=0
func _initialize() -> void:
    create_timer(600.0,true,false,true).timeout.connect(func():quit(3))
    call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D7H_CHECK_FAIL "+tag);quit(2);return false
    count+=1;print("93D7H_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size():return false
        for k in a:
            if not b.has(k) or not same(a[k],b[k]):return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size():return false
        for i in range(a.size()):
            if not same(a[i],b[i]):return false
        return true
    if (a is int or a is float) and (b is int or b is float):return float(a)==float(b)
    return typeof(a)==typeof(b) and a==b
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_T8H_MODE")
    var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8H_INPUT")))
    if not ck(data is Dictionary and mode in ["BEFORE","AFTER"],"INPUT"):return
    var bridge: RefCounted=BridgeH.new()
    OS.set_environment("JN_O13_T8H_EXPLICIT_TEST","0")
    if not ck(bridge.call("read_h",data["key"]).get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8H_EXPLICIT_TEST","1")
    OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(bridge.call("read_h",data["key"]).get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0")
    if not ck(bridge.call("read_h","WRONG").get("reason")=="IDENTITY","IDENTITY_FENCE"):return
    var v: Dictionary=bridge.call("read_h",data["key"])
    if mode=="BEFORE":
        if not ck(v.get("reason")=="NOT_PERSISTED" and not v.get("ok",false) and not v.has("account") and v["event_intents"].is_empty(),"UNPUBLISHED_FENCE"):return
    else:
        if not ck(v.get("ok",false) and v.get("generation")==288 and v.get("token")==data["token"] and v.get("receipt_sha256")==data["receipt_sha256"],"PERSISTED_RECEIPT"):return
        if not ck(same(v["account"],data["state"]),"ACTUAL_ACCOUNT_READBACK"):return
        if not ck(v["phase_order"]==["SETTLING","LAST_HIT","BOX_REVEAL_COMPLETE"],"PHASE_ORDER"):return
        if not ck(same(v["normal"],data["normal"]) and same(v["reward_amounts"],{"AddMoney":13,"AddGold":2,"AddExploit":7,"AddExp":5}),"NORMAL_RECEIPT"):return
        if not ck(same(v["last_hit"],data["last_hit"]),"LAST_HIT_RECEIPT"):return
        if not ck(same(v["box_hit_only"],data["box_hit_only"]) and v["box_hit_only"].size()==1 and v["box_hit_only"][0]["m_hit"]==1,"BOX_HIT_ONLY"):return
        if not ck(not v["normal_catalog_ready"] and not v["last_hit_catalog_ready"] and v["box_hit_projection_ok"],"EXISTING_PAGE_CATALOG_BOUNDARY"):return
        if not ck(not v["box_visual_ready"] and not v["live_page_binding_allowed"] and v["blockers"].size()==8,"NATIVE_PAGE_FENCE"):return
        if not ck(v["skip_settling"] and v["skip_popup_grants"] and not v["published"] and not v["settlement_authorized"],"NO_SECOND_GRANT"):return
        if not ck(same(v["historical_events"],data["events"]) and v["event_intents"].is_empty(),"NO_EVENT_REDISPATCH"):return
        var copy_v: Dictionary=v.duplicate(true);copy_v["account"]["resources"]["m_money"]=0;copy_v["normal"].clear()
        if not ck(same(v,bridge.call("read_h",data["key"])) and not same(v,copy_v),"DETACHED_REOPEN"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8H_WITNESS"),FileAccess.WRITE)
    if not ck(f!=null,"WITNESS"):return
    f.store_string(JSON.stringify(v));f.close()
    print("93D7H_PASS mode="+mode+" checks="+str(count));quit(0)
