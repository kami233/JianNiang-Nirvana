extends SceneTree
const Account=preload("res://scripts/original_brain/original_a10_equipment_matrix_account_stage91a10.gd")
const Store=preload("res://scripts/original_brain/original_a10_equipment_matrix_store_stage91a10.gd")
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
        push_error("A12O11A10_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A10_CHECK_PASS "+tag);return true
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
func op(p: Dictionary) -> Array:
    return [{"kind":Store.A10_KIND,"wire":{"tx_id":p["tx"],"request_code":1056,"response_code":1,"dest":122,"body":p["body"].duplicate(true),"ack":null}}]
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
    print("A12O11A10_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"attrs":a,"master_raw":v["master"]["raw"],"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A10_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["FIRST","SECOND","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A10_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A10_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"ACCOUNT_FENCE"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view();var start: int=18 if mode=="FIRST" else 22 if mode=="SECOND" else 26
    if not check(int(v["generation"])==start and v["master_blocked"]==14 and not v["real_player_bound"] and packet_ok(v),"HEAD_PACKET"): return
    var original: Dictionary=v.duplicate(true);var a: Dictionary=attrs()
    if not check(attrs_ok(a) and assets(v).size()==6 and unchanged(original),"HEAD_ATTRIBUTES_READONLY"): return
    witness(v,a)
    if mode=="REOPEN":
        if not check(bag_ids(v)==[704,705,706,702] and slot_ids(v,901)==[[5,703],[0,701]] and slot_ids(v,905).is_empty(),"FINAL_OWNERSHIP"): return
        for p in Store.A10_PLAN:
            var dup: Dictionary=submit(op(p),v)
            if not check(dup.get("ok",false) and dup.get("duplicate",false) and not dup.get("published",false) and dup.get("event_intents",["BAD"]).is_empty() and unchanged(v),"REPLAY_"+str(p["gen"])): return
    else:
        var first: int=start-18
        for i in range(first,first+4):
            var p: Dictionary=Store.A10_PLAN[i];var label: String=str(p["gen"])
            if i==3:
                if not check(denied(op(Store.A10_PLAN[5]),v),"SKIP_SWAP_ORDER_DENIED"): return
            var bad: Array=op(p);bad[0]["wire"]["response_code"]=2
            if not check(denied(bad,v),"NG_"+label): return
            bad=op(p);bad[0]["wire"]["body"]["m_from_card_inst_id"]=999
            if not check(denied(bad,v),"ORIGIN_"+label): return
            bad=op(p);bad[0]["wire"]["body"]["m_slot_idx"]=1
            if not check(denied(bad,v),"SLOT_"+label): return
            bad=op(p);bad[0]["wire"]["body"]["m_from_card"]=int(p["body"]["m_from_card"])
            if not check(denied(bad,v),"BOOL_"+label): return
            var stale: Dictionary=v.duplicate(true);stale["token"]="bad"
            if not check(not submit(op(p),stale).get("ok",false) and unchanged(v),"STALE_"+label): return
            var pre: Dictionary=v.duplicate(true);var res: Dictionary=submit(op(p),v)
            if not check(res.get("ok",false) and res.get("published",false) and same(res.get("event_intents"),p["events"]),"COMMIT_"+label): return
            v=view()
            if not check(int(v["generation"])==int(p["gen"]) and packet_ok(v) and same(core(v),core(original)) and same(assets(v),assets(original)),"STATE_"+label): return
            if not check(same(bag_ids(v),p["bag"]) and same(slot_ids(v,901),p["slots901"]) and same(slot_ids(v,905),p["slots905"]),"OWNERS_"+label): return
            a=attrs();witness(v,a)
            if not check(attrs_ok(a) and unchanged(v) and (int(p["gen"])!=24 or [a["905"]["hp"],a["905"]["att"],a["905"]["def"]]==[597,354,150]) and (int(p["gen"])!=26 or [a["905"]["hp"],a["905"]["att"],a["905"]["def"]]==[597,301,150]),"ATTRS_"+label): return
            var dup: Dictionary=submit(op(p),pre)
            if not check(dup.get("ok",false) and dup.get("duplicate",false) and not dup.get("published",false) and dup.get("event_intents",["BAD"]).is_empty() and unchanged(v),"DUP_"+label): return
    if not check(account.call("close_account"),"CLOSE"): return
    active=false
    print("A12O11A10_SMOKE_PASS mode=%s checks=%d master_blocked=14"%[mode,checks]);finish(0)
