extends SceneTree
const ReplayScript=preload("res://scripts/original_brain/original_equipment_state_replay_stage87.gd")
var checks: int=0
var replay_port: RefCounted=ReplayScript.new()
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11O7_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11O7_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func gear(iid: int,cfg: int=221111001) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":cfg,"m_level":3,"m_enchant_level":1,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0}
func fixture() -> Dictionary:
    return {"version":1,"scope":"ISOLATED_EQUIPMENT_RESPONSE_REPLAY","snapshot":{
        "m_card_set":{"m_cards":[{"m_card_id":156502004,"m_card_inst_id":1,"m_level":30,"m_NowHp":7,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(101)}]},{"m_card_id":156502005,"m_card_inst_id":2,"m_level":12,"m_NowHp":8,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(104)}]}]},
        "m_fabao_set":{"m_fabaos":[gear(102),gear(103),gear(105,257100601)]},
        "m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":3},{"m_item_id":617101001,"m_quantity":2}]},"m_money":12345,"m_gold":17},"responses":[]}
func response(seq: int,code: int,p: Dictionary) -> Dictionary:
    return {"seq":seq,"tx_id":"fixture:%d"%seq,"request_code":code,"dest":122,"response_code":1,"packet":p}
func equip(seq: int,card: int,slot: int,iid: int,host: int=0) -> Dictionary:
    return response(seq,1056,{"m_card_inst_id":card,"m_slot_idx":slot,"m_fabao_inst_id":iid,"m_from_card_inst_id":host,"m_from_card":host>0})
func loc(r: Dictionary,iid: int) -> Dictionary:
    for row in r.get("rows",[]):
        if int(row["fabao"]["m_fabao_inst_id"])==iid: return row["location"]
    return {}
func rejected(d: Dictionary) -> bool:
    var r: Dictionary=replay_port.call("replay",d)
    return not r.get("ok",true) and not r.get("published",true) and not r.has("rows") and not r.get("gameplay_authorized",true)
func _run() -> void:
    var d: Dictionary=fixture()
    var original: Dictionary=d.duplicate(true)
    var r: Dictionary=replay_port.call("replay",d)
    if not check(r.get("ok",false) and r.get("equipment_count")==5 and r.get("bag_count")==3 and not r.get("gameplay_authorized",true),"MULTI_INSTANCE_GENESIS"): return
    if not check(loc(r,101)=={"where":"EQUIPPED","card":1,"slot":0} and loc(r,102)=={"where":"BAG"} and loc(r,104)=={"where":"EQUIPPED","card":2,"slot":0},"SOURCE_BAG_AND_SLOT_TOPOLOGY"): return
    if not check(r.get("item_rows")==[{"m_item_id":8001,"m_quantity":3}] and r.get("chip_rows")==[{"m_item_id":617101001,"m_quantity":2}] and r.get("m_money")==12345 and r.get("m_gold")==17,"SOURCE_ITEM_CHIP_CURRENCY_PARTITION"): return
    var bad: Dictionary=d.duplicate(true)
    bad["snapshot"].erase("m_other_item_set")
    if not check(rejected(bad),"UNKNOWN_INVENTORY_FENCE"): return
    bad=d.duplicate(true)
    bad["snapshot"]["m_fabao_set"]["m_fabaos"].append(gear(101))
    if not check(rejected(bad),"DUPLICATE_BAG_AND_EQUIPPED_FENCE"): return
    bad=d.duplicate(true)
    bad["snapshot"]["m_card_set"]["m_cards"][0]["m_slots"].append({"m_slot_idx":0,"m_fabao":gear(111)})
    if not check(rejected(bad),"DUPLICATE_SLOT_FENCE"): return
    bad=d.duplicate(true)
    bad["snapshot"]["m_card_set"]["m_cards"][1]["m_slots"][0]["m_slot_idx"]=2
    if not check(rejected(bad),"INITIAL_LOCKED_SLOT_FENCE"): return
    bad=d.duplicate(true)
    bad["snapshot"]["m_other_item_set"]["m_items"].append({"m_item_id":999999999,"m_quantity":1})
    if not check(rejected(bad),"UNKNOWN_ITEM_FENCE"): return
    bad=d.duplicate(true)
    bad["snapshot"]["m_gold"]=true
    if not check(rejected(bad),"INVALID_CURRENCY_FENCE"): return
    d["responses"].append(equip(1,1,2,102))
    r=replay_port.call("replay",d)
    if not check(r.get("ok",false) and loc(r,102)=={"where":"EQUIPPED","card":1,"slot":2} and r.get("bag_count")==2,"BAG_EQUIP"): return
    d["responses"].append(equip(2,1,2,101,1))
    r=replay_port.call("replay",d)
    if not check(r.get("ok",false) and loc(r,101).get("slot")==2 and loc(r,102).get("slot")==0 and r.get("bag_count")==2,"SAME_CARD_SWAP"): return
    d["responses"].append(equip(3,2,0,101,1))
    r=replay_port.call("replay",d)
    if not check(r.get("ok",false) and loc(r,101)=={"where":"EQUIPPED","card":2,"slot":0} and loc(r,104)=={"where":"BAG"} and r.get("bag_count")==3,"CROSS_CARD_REPLACEMENT"): return
    d["responses"].append(equip(4,1,3,105))
    r=replay_port.call("replay",d)
    if not check(r.get("ok",false) and loc(r,105)=={"where":"EQUIPPED","card":1,"slot":3},"ASSISTANT_INSTANCE_EQUIP"): return
    var prefix: Dictionary=d.duplicate(true)
    bad=d.duplicate(true)
    bad["responses"].append(equip(5,2,2,103))
    if not check(rejected(bad) and replay_port.call("replay",d)==r,"INVALID_LATE_RESPONSE_NO_PARTIAL_PUBLISH"): return
    bad=d.duplicate(true)
    bad["responses"].append(equip(5,1,0,101,1))
    if not check(rejected(bad),"OWNER_MISMATCH_FENCE"): return
    bad=d.duplicate(true)
    bad["responses"].append(equip(5,1,0,103))
    bad["responses"][4]["response_code"]=2
    if not check(rejected(bad),"FAILED_RESPONSE_FENCE"): return
    bad=d.duplicate(true)
    bad["responses"][3]["tx_id"]=bad["responses"][0]["tx_id"]
    if not check(rejected(bad),"REPLAY_TX_FENCE"): return
    bad=d.duplicate(true)
    bad["responses"][3]["seq"]=5
    if not check(rejected(bad),"SEQUENCE_GAP_FENCE"): return
    bad=d.duplicate(true)
    bad["responses"][0]["packet"]["m_slot_idx"]=2.5
    if not check(rejected(bad),"FRACTIONAL_PACKET_FENCE"): return
    d["responses"].append(response(5,1057,{"m_card_inst_id":1,"m_slot_idx":0}))
    r=replay_port.call("replay",d)
    if not check(r.get("ok",false) and loc(r,102)=={"where":"BAG"} and loc(r,105).get("slot")==3,"UNEQUIP_ONE"): return
    d["responses"].append(response(6,1077,{"m_card_inst_id":1}))
    d["responses"].append(response(7,1077,{"m_card_inst_id":2}))
    r=replay_port.call("replay",d)
    if not check(r.get("ok",false) and r.get("equipment_count")==5 and r.get("bag_count")==5 and r["cards"][0]["m_slots"].is_empty() and r["cards"][1]["m_slots"].is_empty(),"UNEQUIP_ALL_CONSERVATION"): return
    if not check(r.get("m_money")==12345 and r.get("m_gold")==17 and r.get("item_rows")==[{"m_item_id":8001,"m_quantity":3}] and r.get("chip_rows")==[{"m_item_id":617101001,"m_quantity":2}] and r["cards"][0].get("m_NowHp")==7 and d["snapshot"]==original["snapshot"],"NON_EQUIPMENT_STATE_AND_INPUT_UNCHANGED"): return
    var saved: String=JSON.stringify(d)
    var reopened: Dictionary=ReplayScript.new().call("replay_json",saved)
    if not check(reopened.get("ok",false) and reopened==r and reopened.get("response_count")==7,"VERSIONED_JSON_REPLAY_ROUNDTRIP"): return
    reopened["rows"][0]["fabao"]["m_level"]=999
    if not check(replay_port.call("replay",d)==r and prefix["responses"].size()==4 and not r.get("gameplay_authorized",true) and r.get("master_blocked")==14,"DETACHED_OUTPUT_AND_MASTER_FENCE"): return
    print("A11O7_EQUIPMENT_STATE_SMOKE_PASS checks=%d master_blocked=14"%checks)
    quit(0)
