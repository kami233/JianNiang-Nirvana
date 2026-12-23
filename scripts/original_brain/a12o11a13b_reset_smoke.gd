extends SceneTree
const Account=preload("res://scripts/original_brain/original_a13b_reset_account_stage91a13b.gd")
const Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const LegacyJournal=preload("res://scripts/original_brain/original_canonical_persistence_stage89d.gd")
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
        push_error("A12O11A13B_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A13B_CHECK_PASS "+tag);return true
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
    print("A12O11A13B_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":attrs(),"gear":gear_views(),"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func offer(v: Dictionary,iid: int,locks: Array,confirmed: bool=false) -> Dictionary:
    return account.call("reset_offer",iid,locks,confirmed,int(v["generation"]),str(v["token"]))
func make_ops(v: Dictionary,q: Dictionary,confirmed: bool,ids: Array,cost: int) -> Array:
    return [{"kind":"A13B_RESET_ACK_V1","orange_confirmed":confirmed,"quoted_cost":q["quote"],"wire":{"seq":1,"tx_id":"A10B_A13B_RESET_"+str(int(v["generation"])),"request_code":1451,"response_code":9003531,"dest":122,"packet":q["packet"].duplicate(true),"result":{"m_prop_id1":ids[0],"m_prop_id2":ids[1],"m_prop_id3":ids[2],"m_cost":cost}}}]
func consumed(v: Dictionary) -> int:
    for row in v["state"]["packet_context"]["m_activity_set"]["m_activities"]:
        if int(row["m_activity_id"])==4: return int(str(row["m_activity_data"]).split(";")[0])
    return -1
func change(gen: int,iid: int,locks: Array,ids: Array,cost: int) -> bool:
    var v: Dictionary=view();var q: Dictionary=offer(v,iid,locks);var tag: String=str(gen)
    if not check(not q.is_empty() and q["quote"]==cost and same(q["locks"],locks),"OFFER_"+tag): return false
    var ops: Array=make_ops(v,q,false,ids,cost)
    var pre: Dictionary=account.call("preview_test",ops,int(v["generation"]),str(v["token"]))
    if not check(pre.get("ok",false) and not pre.get("published",true) and unchanged(v),"PREVIEW_"+tag): return false
    var bad: Array=ops.duplicate(true);bad[0]["wire"]["response_code"]=2
    if not check(deny_ops(bad,v),"NG_"+tag): return false
    bad=ops.duplicate(true);bad[0]["wire"]["packet"]["m_card_inst_id"]=999
    if not check(deny_ops(bad,v),"OWNER_"+tag): return false
    bad=ops.duplicate(true);bad[0]["quoted_cost"]=cost+1
    if not check(deny_ops(bad,v),"QUOTE_"+tag): return false
    bad=ops.duplicate(true);bad[0]["wire"]["result"]["m_cost"]=9999
    if not check(deny_ops(bad,v),"BALANCE_"+tag): return false
    bad=ops.duplicate(true);bad[0]["wire"]["result"]["m_prop_id3"]=65535
    if not check(deny_ops(bad,v),"PROP_"+tag): return false
    if not check(not account.call("submit_test",ops[0]["wire"]["tx_id"],ops,int(v["generation"]),"stale").get("ok",false) and unchanged(v),"STALE_"+tag): return false
    var ret: Dictionary=submit(ops,v)
    print("A13BH_COMMIT_DIAGNOSTIC "+JSON.stringify({"target":gen,"ok":ret.get("ok",false),"published":ret.get("published",false),"reason":ret.get("reason",""),"generation":ret.get("generation",-1),"events":ret.get("event_intents",[])}))
    if not check(ret.get("ok",false) and ret.get("published",false) and same(ret["event_intents"],["Event_FabaoList_Changed","Event_Gold_Changed","Event_ActiveList_Changed"]),"COMMIT_"+tag): return false
    var after: Dictionary=view();var rt: Dictionary=account.call("runtime_gear",iid)
    if not check(int(after["generation"])==gen and same(after["state"],pre["state"]) and packet_ok(after),"EXACT_"+tag): return false
    if not check(same(rt.get("props",[]),ids) and rt.get("level")==gear(v,iid)["m_level"] and rt.get("enchant_level")==gear(v,iid)["m_enchant_level"] and unchanged(after),"RUNTIME_"+tag): return false
    if not check(int(after["state"]["resources"]["m_gold"])==int(v["state"]["resources"]["m_gold"])-cost and consumed(after)==consumed(v)+cost,"CONSUME_"+tag): return false
    witness(after)
    if not check(submit(ops,v).get("ok",false) and unchanged(after),"REPLAY_"+tag): return false
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A13B_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["FIRST","SECOND","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A13B_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123) and Store.new().call("_journal_limit")==64,"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A13B_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"ACCOUNT_FENCE"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    if not check(LegacyJournal.new().call("_journal_limit")==64 and account.get("_store").call("_journal_limit")==256,"JOURNAL_LIMIT_SCOPE"): return
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view();var gen: int={"FIRST":63,"SECOND":65,"REOPEN":67}[mode]
    if not check(int(v["generation"])==gen and v["master_blocked"]==14 and not v["real_player_bound"] and packet_ok(v),"HEAD_PACKET"): return
    var a: Dictionary=attrs();var gs: Dictionary=gear_views();var ok: bool=true
    for k in a: ok=ok and a[k].get("ok",false)
    for k in gs: ok=ok and not gs[k].is_empty()
    if not check(ok and gs.size()==6 and unchanged(v),"READ_ONLY"): return
    witness(v)
    if mode=="FIRST":
        if not check(offer(v,702,[],true).is_empty() and unchanged(v),"LEVEL23_FENCE"): return
        var setup: Array=[Store.A13B_SETUP.duplicate(true)]
        var bad: Array=setup.duplicate(true);bad[0]["gold_add"]=51
        if not check(deny_ops(bad,v),"SETUP_SCOPE"): return
        var ret: Dictionary=submit(setup,v)
        if not check(ret.get("ok",false) and ret.get("published",false) and same(ret["event_intents"],["TEST_ONLY_LEVEL_AND_GOLD_STOCK"]),"SETUP_COMMIT"): return
        var after: Dictionary=view()
        if not check(int(after["generation"])==64 and int(after["state"]["packet_context"]["m_level"])==23 and int(after["state"]["resources"]["m_gold"])==81 and consumed(after)==50 and packet_ok(after),"SETUP_EXACT"): return
        if not check(submit(setup,v).get("ok",false) and unchanged(after),"SETUP_REPLAY"): return
        witness(after)
        if not check(offer(after,705,[],true).is_empty() and unchanged(after),"DEVELOP0_FENCE"): return
        if not check(offer(after,702,[],false).is_empty() and not offer(after,702,[],true).is_empty() and unchanged(after),"ORANGE_CONFIRM"): return
        if not check(offer(after,702,[0,0],true).is_empty() and offer(after,702,[0,1,2],true).is_empty() and offer(after,702,[true],true).is_empty() and offer(after,702,[3],true).is_empty(),"LOCK_FENCES"): return
        var q: Dictionary=offer(after,702,[1]);var q2: Dictionary=offer(after,702,[0,1])
        if not check(q.get("quote")==15 and q2.get("quote")==30 and q["packet"]["m_lock_prop_idx1"]==1 and q["packet"]["m_lock_prop_idx2"]==-1 and not q.get("orange",true),"LOCK_COSTS"): return
        var bad_lock: Array=make_ops(after,q,false,[601,74,201],15)
        if not check(deny_ops(bad_lock,after),"LOCKED_ORANGE_FENCE"): return
        var quote: Dictionary=offer(after,701,[])
        var alt: Array=make_ops(after,quote,false,[152,201,52],4)
        var pre: Dictionary=account.call("preview_test",alt,64,str(after["token"]))
        if not check(pre.get("ok",false) and int(pre["state"]["resources"]["m_gold"])==77 and unchanged(after),"RECEIPT_COST_AUTHORITY"): return
        if not change(65,701,[],[152,201,52],5): return
        if not check(same(a,attrs()),"BAG_ATTR_UNCHANGED"): return
    elif mode=="SECOND":
        if not change(66,702,[1],[601,75,201],15): return
        if not check(not same(a,attrs()) and same(a["902"],attrs()["902"]),"WORN_ATTR_CHANGED"): return
        if not change(67,702,[0,1],[601,75,700],30): return
        if not check(int(view()["state"]["resources"]["m_gold"])==31 and consumed(view())==100,"FINAL_GOLD_CONSUME"): return
    else:
        if not check(int(v["state"]["resources"]["m_gold"])==31 and consumed(v)==100 and same(gs["702"]["props"],[601,75,700]),"FINAL_RESOURCES"): return
        var head: Dictionary=account.get("_store").call("load_latest")
        for tx in ["A10B_A13B_SETUP_63","A10B_A13B_RESET_64","A10B_A13B_RESET_65","A10B_A13B_RESET_66"]:
            var ops: Array=head["transactions"][tx]["ops"]
            if not check(submit(ops,v).get("ok",false) and unchanged(v),"HISTORY_"+tx): return
        var bad: Array=head["transactions"]["A10B_A13B_RESET_66"]["ops"].duplicate(true);bad[0]["wire"]["result"]["m_cost"]=29
        if not check(deny_ops(bad,v),"TX_CONFLICT"): return
    if not check(account.call("close_account"),"OWNER_RELEASE"): return
    active=false
    print("A12O11A13B_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
