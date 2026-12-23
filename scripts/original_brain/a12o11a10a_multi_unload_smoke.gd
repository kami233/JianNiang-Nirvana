extends SceneTree
const Account=preload("res://scripts/original_brain/original_a10a_multi_unload_account_stage91a10a.gd")
const Store=preload("res://scripts/original_brain/original_a10a_multi_unload_store_stage91a10a.gd")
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
        push_error("A12O11A10A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A10A_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func view() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return bool(Store.new().call("_same",a,b))
func card(v: Dictionary,iid: int) -> Dictionary:
    for c in v["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func bag_ids(v: Dictionary) -> Array:
    var ids: Array=[]
    for g in v["state"]["bag"]: ids.append(int(g["m_fabao_inst_id"]))
    return ids
func op() -> Array:
    return [{"kind":Store.A10A_KIND,"wire":{"tx_id":Store.A10A_TX,"request_code":1077,"response_code":1,"dest":122,"body":{"m_card_inst_id":901},"ack":null}}]
func submit(ops: Array,v: Dictionary) -> Dictionary:
    return account.call("submit_test",ops[0]["wire"]["tx_id"],ops,int(v["generation"]),str(v["token"]))
func unchanged(v: Dictionary) -> bool:
    return same(view(),v)
func denied(ops: Array,v: Dictionary) -> bool:
    return not submit(ops,v).get("ok",false) and unchanged(v)
func packet_ok(v: Dictionary) -> bool:
    return same(v["master"]["raw"],Store.new().call("packet_from_state",v["state"]))
func assets(v: Dictionary) -> Dictionary:
    var out: Dictionary={}
    for g in v["state"]["bag"]: out[str(int(g["m_fabao_inst_id"]))]=g
    for c in v["state"]["cards"]:
        for s in c["m_slots"]:
            var g: Dictionary=s["m_fabao"];out[str(int(g["m_fabao_inst_id"]))]=g
    return out
func slot_ids(v: Dictionary,iid: int) -> Array:
    var out: Array=[]
    for s in card(v,iid)["m_slots"]: out.append([int(s["m_slot_idx"]),int(s["m_fabao"]["m_fabao_inst_id"])])
    return out
func attrs() -> Dictionary:
    var out: Dictionary={}
    for iid in [901,902,903,904,905]: out[str(iid)]=account.call("attributes",iid)
    return out
func attrs_ok(a: Dictionary) -> bool:
    for iid in ["901","902","903","904","905"]:
        if not a.get(iid,{}).get("ok",false): return false
    return true
func core(v: Dictionary) -> Dictionary:
    var s: Dictionary=v["state"].duplicate(true);s.erase("bag")
    for c in s["cards"]: c.erase("m_slots")
    return s
func witness(v: Dictionary,a: Dictionary) -> void:
    print("A12O11A10A_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"attrs":a,"master_raw":v["master"]["raw"],"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A10A_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A10A_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A10A_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"ACCOUNT_FENCE"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view();var initial: Dictionary=v.duplicate(true);var a: Dictionary=attrs()
    if not check(int(v["generation"])==(26 if mode=="COMMIT" else 27) and v["master_blocked"]==14 and not v["real_player_bound"] and packet_ok(v),"HEAD_PACKET"): return
    if not check(attrs_ok(a) and assets(v).size()==6 and unchanged(initial),"HEAD_READONLY"): return
    witness(v,a)
    var store: RefCounted=Store.new()
    if mode=="COMMIT":
        if not check(bag_ids(v)==[704,705,706,702] and slot_ids(v,901)==[[5,703],[0,701]] and int(v["state"]["capacity"]["m_num_fabao_slots"])==8,"V26_OWNERS"): return
        if not check([a["901"]["hp"],a["901"]["att"],a["901"]["def"]]==[1380,764,404],"V26_ATTRS"): return
        for cap in [8,6,5,4]:
            var detached: Dictionary=v["state"].duplicate(true);detached["capacity"]["m_num_fabao_slots"]=cap
            var prior: Dictionary=detached.duplicate(true);var r: Dictionary=store.call("preview_unload",detached,901)
            var ok: bool=r.get("ok",false)==(cap>=6) and same(detached,prior) and unchanged(v)
            if cap>=6 and ok:
                ok=same(r["moved"],[701,703]) and same(r["event_intents"],["Event_FabaoList_Changed","Event_FabaoList_Changed","Event_Card_Changed"]) and r["state"]["bag"].size()==6 and int(r["state"]["capacity"]["m_num_fabao_slots"])==cap
            elif cap<6 and ok: ok=r.get("reason")=="A10A_CAPACITY" and not r.has("state")
            print("A12O11A10A_CAPACITY_WITNESS "+JSON.stringify({"cap":cap,"bag_before":4,"return_count":2,"allowed":r.get("ok",false),"input_unchanged":same(detached,prior),"account_unchanged":unchanged(v),"moved":r.get("moved",[]),"reason":r.get("reason","")}))
            if not check(ok,"CAPACITY_"+str(cap)): return
        if not check(not store.call("unload_capacity",4,0,8) and not store.call("unload_capacity",-1,2,8) and not store.call("unload_capacity",9,1,8),"INVALID_CAPACITY_INPUT"): return
        var bad: Array=op();bad[0]["wire"]["response_code"]=2
        if not check(denied(bad,v),"NG_DENIED"): return
        bad=op();bad[0]["wire"]["body"]["m_card_inst_id"]=905
        if not check(denied(bad,v),"WRONG_CARD_DENIED"): return
        bad=op();bad[0]["wire"]["request_code"]=1057
        if not check(denied(bad,v),"WRONG_PROTOCOL_DENIED"): return
        bad=op();bad[0]["wire"]["body"]["m_slot_idx"]=0
        if not check(denied(bad,v),"EXTRA_FIELD_DENIED"): return
        bad=op();bad[0]["wire"]["tx_id"]="A10A_OTHER"
        if not check(denied(bad,v),"WRONG_TX_DENIED"): return
        var stale: Dictionary=v.duplicate(true);stale["token"]="bad"
        if not check(not submit(op(),stale).get("ok",false) and unchanged(v),"STALE_DENIED"): return
        var res: Dictionary=submit(op(),v)
        if not check(res.get("ok",false) and res.get("published",false) and same(res.get("event_intents"),["Event_FabaoList_Changed","Event_FabaoList_Changed","Event_Card_Changed"]),"COMMIT_27"): return
        v=view();a=attrs();witness(v,a)
        if not check(int(v["generation"])==27 and packet_ok(v) and same(core(v),core(initial)) and same(assets(v),assets(initial)),"V27_EXACT"): return
    if not check(bag_ids(v)==[704,705,706,702,701,703] and slot_ids(v,901).is_empty() and slot_ids(v,905).is_empty(),"REVERSE_RETURN_ORDER"): return
    if not check(attrs_ok(a) and [a["901"]["hp"],a["901"]["att"],a["901"]["def"]]==[1380,708,404] and unchanged(v),"V27_ATTRIBUTES"): return
    if not check(not store.call("preview_unload",v["state"],901).get("ok",false) and unchanged(v),"EMPTY_DENIED"): return
    var dup: Dictionary=submit(op(),initial)
    if not check(dup.get("ok",false) and dup.get("duplicate",false) and not dup.get("published",false) and dup.get("event_intents",["BAD"]).is_empty() and unchanged(v),"REPLAY_NO_WRITE"): return
    if not check(account.call("close_account"),"CLOSE"): return
    active=false
    print("A12O11A10A_SMOKE_PASS mode=%s checks=%d master_blocked=14"%[mode,checks]);finish(0)
