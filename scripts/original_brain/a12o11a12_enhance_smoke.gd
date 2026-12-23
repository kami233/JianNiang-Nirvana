extends SceneTree
const Account=preload("res://scripts/original_brain/original_a12_enhance_account_stage91a12.gd")
const Store=preload("res://scripts/original_brain/original_a12_enhance_store_stage91a12.gd")
const A12EnhancePreview=preload("res://scripts/original_brain/original_enhance_projection_stage78.gd")
var account: RefCounted=Account.new()
var active: bool=false
var finished: bool=false
var checks: int=0
func finish(code: int) -> void:
    if finished: return
    finished=true
    if active:
        if not account.call("close_account"): code=2
        active=false
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A12O11A12_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A12_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func view() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return bool(Store.new().call("_same",a,b))
func unchanged(v: Dictionary) -> bool: return same(view(),v)
func attrs() -> Dictionary:
    var a: Dictionary={}
    for i in [901,902,903,904,905]: a[str(i)]=account.call("attributes",i)
    return a
func gear_views() -> Dictionary:
    var out: Dictionary={}
    for i in [701,702,703,704,705,706]: out[str(i)]=account.call("runtime_gear",i)
    return out
func gear(v: Dictionary,iid: int) -> Dictionary:
    return Store.new().call("_a10b_location",v["state"],iid).get("gear",{})
func offer(v: Dictionary,iid: int) -> Dictionary:
    return account.call("offer",iid,int(v["generation"]),str(v["token"]))
func submit(ops: Array,v: Dictionary) -> Dictionary:
    return account.call("submit_test",ops[0]["wire"]["tx_id"],ops,int(v["generation"]),str(v["token"]))
func deny_ops(ops: Array,v: Dictionary) -> bool:
    return not submit(ops,v).get("ok",false) and unchanged(v)
func packet_ok(v: Dictionary) -> bool:
    return same(v["master"]["raw"],Store.new().call("packet_from_state",v["state"]))
func witness(v: Dictionary) -> void:
    print("A12O11A12_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":attrs(),"gear":gear_views(),"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func op_for(v: Dictionary,iid: int,host: int,auto: bool,cost: int,deltas: Array) -> Array:
    return [{"kind":"A12_ENHANCE_ACK_V1","preview_cost":offer(v,iid).get("cost",-1),"wire":{"seq":1,"tx_id":"A10B_ENHANCE_"+str(int(v["generation"])),"request_code":1058,"dest":122,"response_code":9002005,"packet":{"m_from_card":host>0,"m_card_inst_id":host,"m_fabao_inst_id":iid,"m_IsAuto":auto},"result":{"m_cost_money":cost,"m_level_add":deltas}}}]
func run_change(gen: int,iid: int,host: int,auto: bool,cost: int,deltas: Array,power_after: int) -> bool:
    var v: Dictionary=view();var q: Dictionary=offer(v,iid);var a: Dictionary=attrs()
    var ops: Array=op_for(v,iid,host,auto,cost,deltas);var label: String=str(gen)
    if not check(q.get("allowed",false) and q["host"]==host and q["level"]==int(gear(v,iid)["m_level"]),"OFFER_"+label): return false
    var p: Dictionary=account.call("preview_test",ops,int(v["generation"]),str(v["token"]))
    if not check(p.get("ok",false) and not p.get("published",true) and unchanged(v),"PREVIEW_"+label): return false
    var bad: Array=ops.duplicate(true);bad[0]["wire"]["response_code"]=2
    if not check(deny_ops(bad,v),"NG_"+label): return false
    bad=ops.duplicate(true);bad[0]["wire"]["packet"]["m_card_inst_id"]=999
    if not check(deny_ops(bad,v),"OWNER_"+label): return false
    bad=ops.duplicate(true);bad[0]["wire"]["result"]["m_cost_money"]=int(v["state"]["resources"]["m_money"])+1
    if not check(deny_ops(bad,v),"BALANCE_"+label): return false
    bad=ops.duplicate(true);bad[0]["wire"]["result"]["m_level_add"]=[255]
    if not check(deny_ops(bad,v),"CAP_"+label): return false
    if not check(not account.call("submit_test",ops[0]["wire"]["tx_id"],ops,int(v["generation"]),"stale").get("ok",false) and unchanged(v),"STALE_"+label): return false
    var events: Array=["Event_Money_Changed"]
    for delta in deltas: events.append("Event_Card_Changed" if host>0 else "Event_FabaoList_Changed")
    var r: Dictionary=submit(ops,v)
    if not check(r.get("ok",false) and r.get("published",false) and same(r["event_intents"],events),"COMMIT_"+label): return false
    var after: Dictionary=view();var expected: Dictionary=v["state"].duplicate(true);var g: Dictionary=Store.new().call("_a10b_location",expected,iid)["gear"]
    for delta in deltas: g["m_level"]=int(g["m_level"])+int(delta)
    expected["resources"]["m_money"]=int(expected["resources"]["m_money"])-cost
    if not check(int(after["generation"])==gen and same(expected,after["state"]) and same(p["state"],after["state"]) and packet_ok(after),"EXACT_"+label): return false
    var runtime: Dictionary=account.call("runtime_gear",iid)
    if not check(runtime.get("level")==g["m_level"] and runtime.get("power")==power_after and unchanged(after),"POWER_"+label): return false
    if not check(same(a,attrs()) and unchanged(after),"ATTR_UNCHANGED_"+label): return false
    witness(after)
    if not check(submit(ops,v).get("ok",false) and unchanged(after),"REPLAY_"+label): return false
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A12_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["FIRST","SECOND","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A12_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A12_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"ACCOUNT_FENCE"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view();var gen: int={"FIRST":49,"SECOND":50,"REOPEN":52}[mode]
    if not check(int(v["generation"])==gen and v["master_blocked"]==14 and not v["real_player_bound"] and packet_ok(v),"HEAD_PACKET"): return
    var gs: Dictionary=gear_views();var aa: Dictionary=attrs();var ok: bool=true
    for iid in gs: ok=ok and not gs[iid].is_empty()
    for iid in aa: ok=ok and aa[iid].get("ok",false)
    if not check(gs.size()==6 and ok and unchanged(v),"HEAD_READONLY"): return
    witness(v)
    var proj: RefCounted=A12EnhancePreview.new()
    if not check(proj.call("cost",1)==20 and proj.call("cost",6)==53 and proj.call("cost",7)==74 and proj.call("cost",8)==102,"SOURCE_COST"): return
    if not check(proj.call("gate","green",20,12,12365)=="QUALITY_CAP" and proj.call("gate","blue",24,12,12365)=="PLAYER_DOUBLE_CAP" and proj.call("gate","green",6,12,52)=="MONEY_INSUFFICIENT","SOURCE_GATES"): return
    if not check(offer(v,999).is_empty() and account.call("offer",701,gen,"stale").is_empty() and unchanged(v),"OFFER_FENCE"): return
    if mode=="FIRST":
        var ops: Array=op_for(v,701,0,false,53,[1]);var bad: Array=ops.duplicate(true)
        bad[0]["wire"]["packet"]["m_IsAuto"]=1
        if not check(deny_ops(bad,v),"BOOL_FENCE"): return
        bad=ops.duplicate(true);bad[0]["wire"]["packet"]["m_cost"]=53
        if not check(deny_ops(bad,v),"WIRE_COST_FENCE"): return
        bad=ops.duplicate(true);bad[0]["preview_cost"]=54
        if not check(deny_ops(bad,v),"PREVIEW_COST_FENCE"): return
        bad=ops.duplicate(true);bad[0]["wire"]["result"]["m_level_add"]=[]
        if not check(deny_ops(bad,v),"EMPTY_VECTOR_FENCE"): return
        bad=ops.duplicate(true);bad[0]["wire"]["result"]["m_level_add"]=[0]
        if not check(deny_ops(bad,v),"ZERO_DELTA_FENCE"): return
        bad=ops.duplicate(true);bad[0]["wire"]["result"]["m_level_add"]=[1,2]
        if not check(deny_ops(bad,v),"MANUAL_VECTOR_FENCE"): return
        bad=ops.duplicate(true);bad[0]["wire"]["result"]["m_cost_money"]=0
        if not check(deny_ops(bad,v),"ZERO_COST_FENCE"): return
        bad=ops.duplicate(true);bad[0]["wire"]["tx_id"]="A10B_ENHANCE_999"
        if not check(deny_ops(bad,v),"TX_GENERATION_FENCE"): return
        if not check(not account.call("submit_test","A10B_ENHANCE_999",ops,gen,v["token"]).get("ok",false) and unchanged(v),"TX_BINDING_FENCE"): return
        var unsafe: Dictionary=v["state"].duplicate(true);unsafe["resources"]["m_money"]=52
        if not check(not Store.new().call("enhancement_offer",unsafe,701).get("allowed",false) and unchanged(v),"DETACHED_MONEY_FENCE"): return
        if not run_change(50,701,0,false,53,[1],108): return
    elif mode=="SECOND":
        if not run_change(51,702,901,false,53,[2],448): return
        if not run_change(52,705,0,true,41,[1,2],96): return
    else:
        if not check(int(v["state"]["resources"]["m_money"])==12218 and gs["701"]["power"]==108 and gs["702"]["power"]==448 and gs["705"]["power"]==96,"FINAL_POWER_MONEY"): return
        var latest: Dictionary=account.get("_store").call("load_latest")
        for i in [49,50,51]:
            var tx: String="A10B_ENHANCE_"+str(i)
            var ops: Array=latest["transactions"][tx]["ops"]
            if not check(submit(ops,v).get("ok",false) and unchanged(v),"HISTORY_REPLAY_"+str(i+1)): return
        var bad: Array=latest["transactions"]["A10B_ENHANCE_49"]["ops"].duplicate(true);bad[0]["wire"]["result"]["m_cost_money"]=54
        if not check(deny_ops(bad,v),"TX_CONFLICT_FENCE"): return
    if not check(account.call("close_account"),"OWNER_RELEASE"): return
    active=false
    print("A12O11A12_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
