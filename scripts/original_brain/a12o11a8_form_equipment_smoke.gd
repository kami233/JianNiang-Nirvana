extends SceneTree
const Account=preload("res://scripts/original_brain/original_a8_form_equipment_handoff_stage91a8.gd")
const Store=preload("res://scripts/original_brain/original_a8_form_equipment_store_stage91a8.gd")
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
        push_error("A12O11A8_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A8_CHECK_PASS "+tag);return true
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
func op(code: int,tx: String,body: Dictionary,ret: int=1) -> Array:
    return [{"kind":Store.A8_KIND,"wire":{"tx_id":tx,"request_code":code,"response_code":ret,"dest":122,"body":body,"ack":null}}]
func form_op() -> Array:
    return op(1054,Store.A8_FORM_TX,{"m_form":{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901},{"m_pos":2,"m_card_inst_id":902}]}})
func equip_op() -> Array:
    return op(1056,Store.A8_EQUIP_TX,{"m_card_inst_id":905,"m_fabao_inst_id":701,"m_from_card_inst_id":0,"m_from_card":false,"m_slot_idx":0})
func unequip_op() -> Array:
    return op(1057,Store.A8_UNEQUIP_TX,{"m_card_inst_id":905,"m_slot_idx":0})
func submit(ops: Array,v: Dictionary) -> Dictionary:
    return account.call("submit_test",ops[0]["wire"]["tx_id"],ops,int(v["generation"]),str(v["token"]))
func unchanged(v: Dictionary) -> bool:
    var n: Dictionary=view()
    return not n.is_empty() and n["token"]==v["token"] and same(n["state"],v["state"])
func denied(ops: Array,v: Dictionary) -> bool:
    return not submit(ops,v).get("ok",false) and unchanged(v)
func published(r: Dictionary,events: Array) -> bool:
    return r.get("ok",false) and r.get("published",false) and same(r.get("event_intents"),events)
func duplicate_ok(r: Dictionary) -> bool:
    return r.get("ok",false) and r.get("duplicate",false) and not r.get("published",false) and r.get("event_intents",["BAD"]).is_empty()
func packet_ok(v: Dictionary) -> bool:
    return same(v["master"]["raw"],Store.new().call("packet_from_state",v["state"]))
func attrs() -> Dictionary:
    var out: Dictionary={}
    for iid in [901,902,903,904,905]: out[str(iid)]=account.call("attributes",iid)
    return out
func attr_ok(rows: Dictionary) -> bool:
    for iid in ["901","902","903","904","905"]:
        if not rows.get(iid,{}).get("ok",false): return false
    return true
func enchant_fill(v: Dictionary) -> Dictionary:
    var raw: Dictionary=card(v,905)
    var runtime: Dictionary={}
    for c in v["master"]["cards"]:
        if int(c["m_card_inst_id"])==905: runtime=c
    if raw.get("m_slots",[]).size()!=1 or runtime.get("m_slots",[]).size()!=1: return {}
    var packet: Dictionary=raw["m_slots"][0]["m_fabao"]
    var filled: Dictionary=runtime["m_slots"][0]["m_fabao"]
    var ids: Array=[]
    var filled_ids: Array=[]
    for i in [1,2,3]:
        var key: String="m_enchant_prop_id"+str(i)
        ids.append(packet.get(key));filled_ids.append(filled.get(key))
    return {"raw_ids":ids,"runtime_ids":filled_ids,"raw_iid":packet.get("m_fabao_inst_id"),"runtime_iid":filled.get("m_fabao_inst_id"),"raw_level":packet.get("m_enchant_level"),"runtime_level":filled.get("m_enchant_level")}
func equipped_attributes_ok(v: Dictionary,rows: Dictionary) -> bool:
    if not attr_ok(rows): return false
    var fill: Dictionary=enchant_fill(v)
    var expected: Dictionary={"raw_ids":[151,200,0],"runtime_ids":[151,200,51],"raw_iid":701,"runtime_iid":701,"raw_level":1,"runtime_level":1}
    var a: Dictionary=rows["905"]
    var g: Dictionary=a["gear"]
    return same(fill,expected) and g["equipped"] and [a["hp"],a["att"],a["def"]]==[597,354,150] and absf(float(g["flat"]["att"])-50.4)<0.000000001 and absf(float(g["pct"]["att"])-0.0084)<0.000000001 and g["flat"]["hp"]==0 and g["flat"]["def"]==0 and g["pct"]["hp"]==0 and g["pct"]["def"]==0
func witness(stage: String,v: Dictionary,rows: Dictionary) -> void:
    var w: Dictionary={"stage":stage,"generation":v["generation"],"token":v["token"],"state":v["state"],"attrs":rows,"master_raw":v["master"]["raw"],"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}
    if stage in ["V15","V15_REOPEN"]:
        w["enchant_fill"]=enchant_fill(v)
        print("A12O11A8H_FILL_WITNESS "+JSON.stringify({"stage":stage,"fill":w["enchant_fill"],"attrs":rows.get("905",{})}))
    print("A12O11A8_WITNESS "+JSON.stringify(w))
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A8_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","UNEQUIP","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A8_EXPLICIT_TEST")
    if not check(not account.call("open_test_account",path,123),"EXPLICIT_FENCE"): return
    OS.set_environment("JN_O11A8_EXPLICIT_TEST","1")
    if not check(not account.call("open_test_account",path,124),"ACCOUNT_FENCE"): return
    if not check(account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    var v: Dictionary=view()
    if not check(v["master_blocked"]==14 and not v["real_player_bound"] and packet_ok(v),"PRIVATE_PACKET"): return
    if mode=="COMMIT":
        if not check(int(v["generation"])==13 and bag_ids(v)==[701,703,704,705,706],"V13_HEAD"): return
        var original: Dictionary=v.duplicate(true)
        var a: Dictionary=attrs()
        if not check(attr_ok(a) and [a["905"]["hp"],a["905"]["att"],a["905"]["def"]]==[597,301,150],"BASE_ATTRIBUTES"): return
        var bad: Array=form_op();bad[0]["wire"]["response_code"]=2
        if not check(denied(bad,v),"NG_FORM_NO_WRITE"): return
        bad=form_op();bad[0]["wire"]["body"]["m_form"]["m_slots"][1]["m_card_inst_id"]=999
        if not check(denied(bad,v),"UNKNOWN_CARD_DENIED"): return
        bad=form_op();bad[0]["wire"]["body"]["m_form"]["m_slots"][1]["m_pos"]=0
        if not check(denied(bad,v),"DUPLICATE_POSITION_DENIED"): return
        bad=form_op();bad[0]["wire"]["body"]["m_form"]["m_form_idx"]=1
        if not check(denied(bad,v),"UNKNOWN_FORM_DENIED"): return
        if not check(denied(equip_op(),v),"ORDER_FENCE"): return
        var stale: Dictionary=v.duplicate(true);stale["token"]="bad"
        if not check(not submit(form_op(),stale).get("ok",false) and unchanged(v),"STALE_HEAD_DENIED"): return
        var res: Dictionary=submit(form_op(),v)
        if not check(published(res,["Event_Form_Changed"]),"FORM_COMMIT"): return
        v=view()
        var expected: Dictionary=original["state"].duplicate(true);expected["forms"][0]["m_slots"][1]["m_pos"]=2
        if not check(int(v["generation"])==14 and same(v["state"],expected) and packet_ok(v),"V14_EXACT"): return
        var ar: Dictionary=attrs()
        if not check(attr_ok(ar),"V14_ATTRIBUTES"): return
        witness("V14",v,ar)
        if not check(duplicate_ok(submit(form_op(),original)) and unchanged(v),"FORM_DUPLICATE"): return
        bad=equip_op();bad[0]["wire"]["response_code"]=2
        if not check(denied(bad,v),"NG_EQUIP_NO_WRITE"): return
        bad=equip_op();bad[0]["wire"]["body"]["m_from_card"]=0
        if not check(denied(bad,v),"WRONG_BOOL_DENIED"): return
        bad=equip_op();bad[0]["wire"]["body"]["m_slot_idx"]=1
        if not check(denied(bad,v),"LOCKED_SLOT_DENIED"): return
        bad=equip_op();bad[0]["wire"]["body"]["m_fabao_inst_id"]=702
        if not check(denied(bad,v),"WRONG_GEAR_DENIED"): return
        bad=equip_op();bad[0]["wire"]["body"]["m_from_card_inst_id"]=901
        if not check(denied(bad,v),"WRONG_ORIGIN_DENIED"): return
        bad=equip_op();bad[0]["wire"]["ack"]={}
        if not check(denied(bad,v),"NONEMPTY_ACK_DENIED"): return
        var pre: Dictionary=v.duplicate(true)
        res=submit(equip_op(),v)
        if not check(published(res,["Event_FabaoList_Changed","Event_Card_Changed"]),"EQUIP_COMMIT"): return
        v=view();expected=pre["state"].duplicate(true)
        var gear: Dictionary=expected["bag"].pop_front()
        expected["cards"][4]["m_slots"].append({"m_slot_idx":0,"m_fabao":gear})
        if not check(int(v["generation"])==15 and same(v["state"],expected) and packet_ok(v),"V15_EXACT"): return
        if not check(bag_ids(v)==[703,704,705,706] and same(card(v,905)["m_slots"][0]["m_fabao"],gear),"GEAR_MOVED_ONCE"): return
        ar=attrs()
        witness("V15",v,ar)
        if not check(equipped_attributes_ok(v,ar),"EQUIP_ATTRIBUTE_REFRESH"): return
        if not check(duplicate_ok(submit(equip_op(),pre)) and unchanged(v),"EQUIP_DUPLICATE"): return
        bad=equip_op();bad[0]["wire"]["tx_id"]="A8_NEW_TX"
        if not check(denied(bad,v),"NEW_TX_REPLAY_DENIED"): return
        bad=equip_op();bad[0]["wire"]["body"]["m_slot_idx"]=2
        if not check(denied(bad,v),"TX_CONFLICT_DENIED"): return
    elif mode=="UNEQUIP":
        if not check(int(v["generation"])==15 and bag_ids(v)==[703,704,705,706] and int(card(v,905)["m_slots"][0]["m_fabao"]["m_fabao_inst_id"])==701,"V15_REOPEN_EXACT"): return
        var a: Dictionary=attrs()
        witness("V15_REOPEN",v,a)
        if not check(equipped_attributes_ok(v,a),"V15_REOPEN_ATTRIBUTES"): return
        var bad: Array=unequip_op();bad[0]["wire"]["response_code"]=2
        if not check(denied(bad,v),"NG_UNEQUIP_NO_WRITE"): return
        bad=unequip_op();bad[0]["wire"]["body"]["m_card_inst_id"]=901
        if not check(denied(bad,v),"OTHER_OWNER_DENIED"): return
        bad=unequip_op();bad[0]["wire"]["body"]["m_slot_idx"]=1
        if not check(denied(bad,v),"EMPTY_SLOT_DENIED"): return
        var pre: Dictionary=v.duplicate(true)
        var res: Dictionary=submit(unequip_op(),v)
        if not check(published(res,["Event_FabaoList_Changed","Event_Card_Changed"]),"UNEQUIP_COMMIT"): return
        v=view()
        var expected: Dictionary=pre["state"].duplicate(true)
        expected["bag"].append(expected["cards"][4]["m_slots"][0]["m_fabao"]);expected["cards"][4]["m_slots"].clear()
        if not check(int(v["generation"])==16 and same(v["state"],expected) and packet_ok(v),"V16_EXACT"): return
        if not check(bag_ids(v)==[703,704,705,706,701] and card(v,905)["m_slots"].is_empty(),"RETURN_TO_BAG_APPEND"): return
        a=attrs()
        if not check(attr_ok(a) and not a["905"]["gear"]["equipped"] and [a["905"]["hp"],a["905"]["att"],a["905"]["def"]]==[597,301,150],"UNEQUIP_ATTRIBUTES_RESTORED"): return
        witness("V16",v,a)
        if not check(duplicate_ok(submit(unequip_op(),pre)) and unchanged(v),"UNEQUIP_DUPLICATE"): return
    else:
        if not check(int(v["generation"])==16 and bag_ids(v)==[703,704,705,706,701] and card(v,905)["m_slots"].is_empty(),"V16_REOPEN_EXACT"): return
        if not check(int(v["state"]["forms"][0]["m_slots"][1]["m_pos"])==2,"V16_FORM_PERSISTED"): return
        var a: Dictionary=attrs()
        if not check(attr_ok(a) and [a["905"]["hp"],a["905"]["att"],a["905"]["def"]]==[597,301,150],"V16_REOPEN_ATTRIBUTES"): return
        for o in [form_op(),equip_op(),unequip_op()]:
            if not duplicate_ok(submit(o,v)) or not unchanged(v): finish(2);return
        if not check(unchanged(v),"THREE_REPLAYS_NO_WRITE"): return
        witness("V16_REOPEN",v,a)
    if not check(account.call("close_account"),"CLOSE_LEASE"): return
    active=false
    print("A12O11A8_SMOKE_PASS mode=%s checks=%d master_blocked=14"%[mode,checks]);finish(0)
