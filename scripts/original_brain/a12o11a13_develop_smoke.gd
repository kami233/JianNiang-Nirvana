extends SceneTree
const Account=preload("res://scripts/original_brain/original_a13_develop_account_stage91a13.gd")
const Store=preload("res://scripts/original_brain/original_a13_develop_store_stage91a13.gd")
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
        push_error("A12O11A13_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A13_CHECK_PASS "+tag);return true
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
func submit(ops: Array,v: Dictionary) -> Dictionary:
    return account.call("submit_test",ops[0]["wire"]["tx_id"],ops,int(v["generation"]),str(v["token"]))
func deny_ops(ops: Array,v: Dictionary) -> bool:
    return not submit(ops,v).get("ok",false) and unchanged(v)
func packet_ok(v: Dictionary) -> bool:
    return same(v["master"]["raw"],Store.new().call("packet_from_state",v["state"]))
func witness(v: Dictionary) -> void:
    print("A12O11A13_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":attrs(),"gear":gear_views(),"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func materials(a: int,b: int) -> Array:
    return [{"m_item_id":7011,"m_quantity":a},{"m_item_id":7012,"m_quantity":b},{"m_item_id":7013,"m_quantity":0},{"m_item_id":7014,"m_quantity":0}]
func offer(v: Dictionary,iid: int,mats: Array) -> Dictionary:
    return account.call("offer",iid,mats,int(v["generation"]),str(v["token"]))
func op_for(v: Dictionary,iid: int,host: int,mats: Array,cost: int,level: int,exp: int) -> Array:
    return [{"kind":"A13_DEVELOP_ACK_V1","wire":{"seq":1,"tx_id":"A10B_A13_DEVELOP_"+str(int(v["generation"])),"request_code":1450,"dest":122,"response_code":9003530,"packet":{"m_from_card":host>0,"m_card_inst_id":host,"m_fabao_inst_id":iid,"m_materials":mats},"context":{"m_cost":cost,"m_old_enchant_level":gear(v,iid)["m_enchant_level"]},"result":{"m_final_level":level,"m_final_exp":exp}}}]
func run_change(gen: int,iid: int,host: int,mats: Array,cost: int,level: int,exp: int) -> bool:
    var v: Dictionary=view();var q: Dictionary=offer(v,iid,mats);var label: String=str(gen)
    if not check(not q.is_empty() and q["cost"]==cost and q["level"]==level and q["exp"]==exp and q["host"]==host,"OFFER_"+label): return false
    var ops: Array=op_for(v,iid,host,mats,cost,level,exp)
    var pre: Dictionary=account.call("preview_test",ops,int(v["generation"]),str(v["token"]))
    if not check(pre.get("ok",false) and not pre.get("published",true) and unchanged(v),"PREVIEW_"+label): return false
    var bad: Array=ops.duplicate(true);bad[0]["wire"]["response_code"]=2
    if not check(deny_ops(bad,v),"NG_"+label): return false
    bad=ops.duplicate(true);bad[0]["wire"]["packet"]["m_card_inst_id"]=999
    if not check(deny_ops(bad,v),"OWNER_"+label): return false
    bad=ops.duplicate(true);bad[0]["wire"]["context"]["m_cost"]=cost+1
    if not check(deny_ops(bad,v),"COST_"+label): return false
    bad=ops.duplicate(true);bad[0]["wire"]["result"]["m_final_exp"]=exp+1
    if not check(deny_ops(bad,v),"RESULT_"+label): return false
    if not check(not account.call("submit_test",ops[0]["wire"]["tx_id"],ops,int(v["generation"]),"stale").get("ok",false) and unchanged(v),"STALE_"+label): return false
    var events: Array=[]
    for row in mats:
        if int(row["m_quantity"])>0: events.append("Event_ItemList_Changed")
    events.append("Event_Money_Changed");events.append("Event_Card_Changed" if host>0 else "Event_FabaoList_Changed")
    var result: Dictionary=submit(ops,v)
    if not check(result.get("ok",false) and result.get("published",false) and same(result["event_intents"],events),"COMMIT_"+label): return false
    var after: Dictionary=view();var g: Dictionary=gear(after,iid);var rt: Dictionary=account.call("runtime_gear",iid)
    if not check(int(after["generation"])==gen and same(after["state"],pre["state"]) and packet_ok(after) and int(g["m_enchant_level"])==level and int(g["m_enchant_exp"])==exp,"EXACT_"+label): return false
    if not check(rt.get("enchant_level")==level and rt.get("enchant_exp")==exp and rt.get("level")==gear(v,iid)["m_level"] and unchanged(after),"RUNTIME_"+label): return false
    witness(after)
    if not check(submit(ops,v).get("ok",false) and unchanged(after),"REPLAY_"+label): return false
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A13_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["FIRST","SECOND","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A13_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A13_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"ACCOUNT_FENCE"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view();var gen: int={"FIRST":57,"SECOND":59,"REOPEN":60}[mode]
    if not check(int(v["generation"])==gen and v["master_blocked"]==14 and not v["real_player_bound"] and packet_ok(v),"HEAD_PACKET"): return
    var a: Dictionary=attrs();var gs: Dictionary=gear_views();var ok: bool=true
    for k in a: ok=ok and a[k].get("ok",false)
    for k in gs: ok=ok and not gs[k].is_empty()
    if not check(ok and gs.size()==6 and unchanged(v),"READ_ONLY"): return
    if not check(Store.new().call("reset_gate",v["state"],702)=="PLAYER_LEVEL_23","RESET_LEVEL_FENCE"): return
    witness(v)
    if mode=="FIRST":
        if not check(offer(v,702,materials(4,0)).is_empty() and unchanged(v),"NO_MATERIAL_FENCE"): return
        var stock: Array=[{"kind":"A13_TEST_STOCK_V1","wire":{"tx_id":"A10B_A13_STOCK_57"},"materials":{"7011":5,"7012":1}}]
        var bad: Array=stock.duplicate(true);bad[0]["materials"]["7011"]=6
        if not check(deny_ops(bad,v),"STOCK_SCOPE"): return
        var rr: Dictionary=submit(stock,v)
        if not check(rr.get("ok",false) and rr.get("published",false) and same(rr["event_intents"],["TEST_ONLY_MATERIAL_STOCK"]),"STOCK_COMMIT"): return
        var after: Dictionary=view()
        if not check(int(after["generation"])==58 and same(after["state"]["resources"]["items"],{"8001":14,"7011":5,"7012":1}) and same(a,attrs()) and packet_ok(after),"STOCK_EXACT"): return
        witness(after)
        if not check(submit(stock,v).get("ok",false) and unchanged(after),"STOCK_REPLAY"): return
        if not check(offer(after,702,materials(6,0)).is_empty() and offer(after,702,materials(0,0)).is_empty() and offer(after,999,materials(1,0)).is_empty(),"MATERIAL_FENCES"): return
        var mm: Array=materials(4,0);mm[1]["m_item_id"]=7011
        if not check(offer(after,702,mm).is_empty(),"DUPLICATE_MATERIAL_FENCE"): return
        mm=materials(4,0);mm[0]["m_quantity"]=true
        if not check(offer(after,702,mm).is_empty(),"BOOL_QUANTITY_FENCE"): return
        var unsafe: Dictionary=after["state"].duplicate(true);unsafe["resources"]["m_money"]=39
        if not check(Store.new().call("develop_offer",unsafe,702,materials(4,0)).is_empty() and unchanged(after),"MONEY_FENCE"): return
        if not run_change(59,702,901,materials(4,0),40,2,0): return
        if not check(not same(attrs(),a),"WORN_ATTR_CHANGED"): return
    elif mode=="SECOND":
        if not run_change(60,701,0,materials(1,1),110,3,0): return
        if not check(same(a,attrs()),"BAG_ATTR_UNCHANGED"): return
    else:
        if not check(int(v["state"]["resources"]["m_money"])==10114 and same(v["state"]["resources"]["items"],{"8001":14}) and int(gear(v,701)["m_enchant_level"])==3 and int(gear(v,702)["m_enchant_level"])==2,"FINAL_RESOURCES"): return
        var head: Dictionary=account.get("_store").call("load_latest")
        for tx in ["A10B_A13_STOCK_57","A10B_A13_DEVELOP_58","A10B_A13_DEVELOP_59"]:
            var ops: Array=head["transactions"][tx]["ops"]
            if not check(submit(ops,v).get("ok",false) and unchanged(v),"HISTORY_"+tx): return
        var bad: Array=head["transactions"]["A10B_A13_DEVELOP_59"]["ops"].duplicate(true);bad[0]["wire"]["result"]["m_final_exp"]=1
        if not check(deny_ops(bad,v),"TX_CONFLICT"): return
    if not check(account.call("close_account"),"OWNER_RELEASE"): return
    active=false
    print("A12O11A13_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
