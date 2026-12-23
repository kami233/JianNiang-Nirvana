extends SceneTree
const Account=preload("res://scripts/original_brain/original_a11a_member_account_stage91a11a.gd")
const Store=preload("res://scripts/original_brain/original_a11a_member_store_stage91a11a.gd")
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
        push_error("A12O11A11A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A11A_CHECK_PASS "+tag);return true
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
    print("A12O11A11A_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"attrs":a,"master_raw":v["master"]["raw"],"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"],"candidates":account.call("candidates",0,int(v["generation"]),str(v["token"]))}))
func candidates(v: Dictionary) -> Dictionary:
    return account.call("candidates",0,int(v["generation"]),str(v["token"]))
func ops_for(ids: Array,v: Dictionary) -> Array:
    return account.call("member_ops",ids,int(v["generation"]),str(v["token"]))
func run_change(ids: Array,gen: int) -> bool:
    var v: Dictionary=view();var ops: Array=ops_for(ids,v)
    if not check(ops.size()==1,"OPS_"+str(gen)): return false
    var p: Dictionary=account.call("preview_test",ops,int(v["generation"]),str(v["token"]))
    if not check(p.get("ok",false) and not p.get("published",true) and unchanged(v),"PREVIEW_"+str(gen)): return false
    var bad: Array=ops.duplicate(true);bad[0]["wire"]["response_code"]=2
    if not check(denied(bad,v),"ACK_DENIED_"+str(gen)): return false
    bad=ops.duplicate(true);bad[0]["wire"]["body"]["m_form"]["m_slots"][0]["m_card_inst_id"]=999
    if not check(denied(bad,v),"BODY_DENIED_"+str(gen)): return false
    if not check(not account.call("submit_test",ops[0]["wire"]["tx_id"],ops,int(v["generation"]),"stale").get("ok",false) and unchanged(v),"STALE_"+str(gen)): return false
    var result: Dictionary=submit(ops,v)
    if not check(result.get("ok",false) and result.get("published",false) and result["event_intents"]==["Event_Form_Changed"],"COMMIT_"+str(gen)): return false
    var after: Dictionary=view();var a: Dictionary=attrs();witness(after,a)
    if not check(int(after["generation"])==gen and same(after["state"],p["state"]) and packet_ok(after) and same(assets(after),assets(v)),"EXACT_"+str(gen)): return false
    if not check(attrs_ok(a) and int(a["902"]["att"])==(2167 if gen==46 else 2197) and int(a["902"]["def"])==(1090 if gen==46 else 1112) and int(a["902"]["hp"])==4289 and unchanged(after),"ATTRS_"+str(gen)): return false
    if not check(submit(ops,v).get("ok",false) and unchanged(after),"REPLAY_"+str(gen)): return false
    return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A11A_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["REMOVE","ADD","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A11A_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A11A_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"ACCOUNT_FENCE"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view();var a: Dictionary=attrs();var gen: int={"REMOVE":45,"ADD":46,"REOPEN":47}[mode]
    if not check(int(v["generation"])==gen and v["master_blocked"]==14 and not v["real_player_bound"] and packet_ok(v),"HEAD_PACKET"): return
    if not check(attrs_ok(a) and assets(v).size()==6 and unchanged(v),"HEAD_READONLY"): return
    witness(v,a)
    var c: Dictionary=candidates(v);var enabled: Array=[]
    for row in c["rows"]:
        if row["enabled"]: enabled.append(int(row["iid"]))
    if not check(c["limit"]==4 and enabled==[902] and c["selected"]==([901] if mode=="ADD" else [902,901]),"CANDIDATE_RULE"): return
    if not check(account.call("candidates",8,gen,v["token"]).is_empty() and account.call("candidates",0,gen,"stale").is_empty(),"CANDIDATE_SCOPE"): return
    if not check(ops_for([901,903],v).is_empty() and ops_for([901,904],v).is_empty() and ops_for([901,905],v).is_empty(),"OTHER_FAMILY_FENCE"): return
    if not check(ops_for([902],v).is_empty() and ops_for([],v).is_empty() and ops_for([901,901],v).is_empty(),"INCUMBENT_EMPTY_DUP_FENCE"): return
    if not check(ops_for(c["selected"],v).is_empty(),"NOOP_FENCE"): return
    var store: RefCounted=account.get("_store")
    if not check([store.call("main_limit",1),store.call("main_limit",8),store.call("main_limit",9),store.call("main_limit",12),store.call("main_limit",14),store.call("main_limit",15)]==[3,3,4,4,4,5],"LEVEL_BOUNDARIES"): return
    var unsafe: Dictionary=v["state"].duplicate(true);unsafe["packet_context"]["m_MyExplitionInfo"]={}
    if not check(store.call("candidate_rows",unsafe,0).is_empty() and unchanged(v),"EXPEDITION_UNKNOWN_FENCE"): return
    c["rows"][0]["enabled"]=true
    if not check(not candidates(v)["rows"][0]["enabled"] and unchanged(v),"DETACHED_CANDIDATES"): return
    if mode=="REMOVE":
        if not run_change([901],46): return
    elif mode=="ADD":
        if not run_change([901,902],47): return
    else:
        if not check(int(a["902"]["att"])==2197 and int(a["902"]["def"])==1112,"RESTORED_ATTRIBUTES"): return
        var latest: Dictionary=store.call("load_latest")
        for i in [45,46]:
            var tx: String="A10B_MEMBER_"+str(i)
            var historical_ops: Array=latest["transactions"][tx]["ops"]
            if not check(submit(historical_ops,v).get("ok",false) and unchanged(v),"HISTORY_REPLAY_"+str(i+1)): return
        var bad: Array=latest["transactions"]["A10B_MEMBER_45"]["ops"].duplicate(true);bad[0]["selected"]=[902]
        if not check(denied(bad,v),"TX_CONFLICT_DENIED"): return
    if not check(account.call("close_account"),"OWNER_RELEASE"): return
    active=false
    print("A12O11A11A_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
