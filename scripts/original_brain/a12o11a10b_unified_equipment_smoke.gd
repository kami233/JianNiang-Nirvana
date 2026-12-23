extends SceneTree
const Account=preload("res://scripts/original_brain/original_a10b_unified_equipment_account_stage91a10b.gd")
const Store=preload("res://scripts/original_brain/original_a10b_unified_equipment_store_stage91a10b.gd")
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
        push_error("A12O11A10B_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A10B_CHECK_PASS "+tag);return true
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
    print("A12O11A10B_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"attrs":a,"master_raw":v["master"]["raw"],"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
const PLAN=[{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"list","wire":{"tx_id":"A10B_DINGYUAN","request_code":1056,"response_code":1,"dest":122,"body":{"m_card_inst_id":902,"m_slot_idx":0,"m_fabao_inst_id":705,"m_from_card_inst_id":0,"m_from_card":false},"ack":null}},{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"list","wire":{"tx_id":"A10B_PROTECTED","request_code":1056,"response_code":1,"dest":122,"body":{"m_card_inst_id":903,"m_slot_idx":0,"m_fabao_inst_id":706,"m_from_card_inst_id":0,"m_from_card":false},"ack":null}},{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"single","wire":{"tx_id":"A10B_SINGLE","request_code":1057,"response_code":1,"dest":122,"body":{"m_card_inst_id":903,"m_slot_idx":0},"ack":null}},{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"list","wire":{"tx_id":"A10B_SUPPORT","request_code":1056,"response_code":1,"dest":122,"body":{"m_card_inst_id":904,"m_slot_idx":0,"m_fabao_inst_id":705,"m_from_card_inst_id":902,"m_from_card":true},"ack":null}},{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"all","wire":{"tx_id":"A10B_SUPPORT_ALL","request_code":1077,"response_code":1,"dest":122,"body":{"m_card_inst_id":904},"ack":null}},{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"list","wire":{"tx_id":"A10B_REARM","request_code":1056,"response_code":1,"dest":122,"body":{"m_card_inst_id":901,"m_slot_idx":0,"m_fabao_inst_id":702,"m_from_card_inst_id":0,"m_from_card":false},"ack":null}},{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"drag","wire":{"tx_id":"A10B_DRAG_OUT","request_code":1056,"response_code":1,"dest":122,"body":{"m_card_inst_id":901,"m_slot_idx":2,"m_fabao_inst_id":702,"m_from_card_inst_id":901,"m_from_card":true},"ack":null}},{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"drag","wire":{"tx_id":"A10B_DRAG_BACK","request_code":1056,"response_code":1,"dest":122,"body":{"m_card_inst_id":901,"m_slot_idx":0,"m_fabao_inst_id":702,"m_from_card_inst_id":901,"m_from_card":true},"ack":null}}]
func preview(ops: Array,v: Dictionary) -> Dictionary:
    return account.call("preview_test",ops,int(v["generation"]),str(v["token"]))
func run_step(i: int) -> bool:
    var v: Dictionary=view();var ops: Array=[PLAN[i].duplicate(true)]
    var p: Dictionary=preview(ops,v)
    if not check(p.get("ok",false) and not p.get("published",true) and unchanged(v),"PREVIEW_"+str(i+28)): return false
    var result: Dictionary=submit(ops,v)
    if not check(result.get("ok",false) and result.get("published",false),"COMMIT_"+str(i+28)): return false
    var after: Dictionary=view();var a: Dictionary=attrs()
    witness(after,a)
    if not check(int(after["generation"])==i+28 and same(after["state"],p["state"]) and packet_ok(after) and same(assets(after),assets(v)) and same(core(after),core(v)),"EXACT_"+str(i+28)): return false
    if not check(attrs_ok(a) and unchanged(after),"ATTRS_"+str(i+28)): return false
    var dup: Dictionary=submit(ops,v)
    return check(dup.get("ok",false) and unchanged(after),"REPLAY_"+str(i+28))
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A10B_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["FIRST","SECOND","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A10B_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A10B_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"ACCOUNT_FENCE"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view();var a: Dictionary=attrs()
    if not check(int(v["generation"])=={"FIRST":27,"SECOND":31,"REOPEN":35}[mode] and v["master_blocked"]==14 and not v["real_player_bound"] and packet_ok(v),"HEAD_PACKET"): return
    if not check(attrs_ok(a) and assets(v).size()==6 and unchanged(v),"HEAD_READONLY"): return
    witness(v,a)
    if mode=="FIRST":
        var bad: Array=[PLAN[0].duplicate(true)];bad[0]["wire"]["body"]["m_slot_idx"]=2
        if not check(denied(bad,v),"LOCKED_SLOT_DENIED"): return
        bad=[PLAN[0].duplicate(true)];bad[0]["wire"]["body"]["m_from_card_inst_id"]=901;bad[0]["wire"]["body"]["m_from_card"]=true
        if not check(denied(bad,v),"WRONG_OWNER_DENIED"): return
        bad=[PLAN[0].duplicate(true)];bad[0]["wire"]["response_code"]=2
        if not check(denied(bad,v),"FAILED_ACK_DENIED"): return
        bad=[PLAN[0].duplicate(true)];bad[0]["wire"]["body"]["m_fabao_inst_id"]=999
        if not check(denied(bad,v),"UNKNOWN_GEAR_DENIED"): return
        bad=[PLAN[0].duplicate(true)];bad[0]["wire"]["body"]["m_card_inst_id"]=999
        if not check(denied(bad,v),"UNKNOWN_CARD_DENIED"): return
        if not check(not account.call("submit_test",PLAN[0]["wire"]["tx_id"],[PLAN[0]],26,str(v["token"])).get("ok",false) and unchanged(v),"STALE_DENIED"): return
        for i in range(4):
            if not run_step(i): return
    elif mode=="SECOND":
        for i in range(4,6):
            if not run_step(i): return
        v=view()
        var bad: Array=[PLAN[5].duplicate(true)];bad[0]["wire"]["tx_id"]="A10B_DUP_FAMILY";bad[0]["wire"]["body"]["m_fabao_inst_id"]=701;bad[0]["wire"]["body"]["m_slot_idx"]=2
        if not check(denied(bad,v),"DUP_FAMILY_DENIED"): return
        bad=[PLAN[6].duplicate(true)];bad[0]["wire"]["body"]["m_slot_idx"]=5
        if not check(denied(bad,v),"DRAG_TYPE_DENIED"): return
        bad=[PLAN[6].duplicate(true)];bad[0]["wire"]["body"]["m_slot_idx"]=0
        if not check(denied(bad,v),"SAME_SLOT_DENIED"): return
        for i in range(6,8):
            if not run_step(i): return
    else:
        for i in range(8):
            var result: Dictionary=submit([PLAN[i]],v)
            if not check(result.get("ok",false) and unchanged(v),"HISTORY_REPLAY_"+str(i+28)): return
        var bad: Array=[PLAN[0].duplicate(true)];bad[0]["wire"]["body"]["m_card_inst_id"]=905
        if not check(denied(bad,v),"TX_CONFLICT_DENIED"): return
    if not check(account.call("close_account"),"CLOSE"): return
    active=false
    print("A12O11A10B_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14");finish(0)
