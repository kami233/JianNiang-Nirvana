extends "res://scripts/original_brain/original_a10a_multi_unload_store_stage91a10a.gd"
# One new test-only port for source-equivalent 1056/1057/1077. Historical kinds replay unchanged.
const A10B_KIND="A10B_UNIFIED_EQUIP_ACK_V1"
const A10B_Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const A10B_Rules=preload("res://scripts/original_brain/original_wearing_rules_stage82.gd")
var _a10b_catalog: RefCounted=A10B_Catalog.new()
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A10B_EXPLICIT_TEST")=="1" and super.attach(path)
func a10b_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A10B_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a10b_op(ops):
        if not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id or not _tx_valid(tx_id) or not tx_id.begins_with("A10B_"): return deny("A10B_TX_BINDING")
        var head: Dictionary=load_latest()
        if not head.get("ok",false): return head
        if int(head["generation"])<27: return deny("A10B_HEAD")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var ops: Array=h["transactions"][tx]["ops"]
        if a10b_op(ops) and (not str(tx).begins_with("A10B_") or ops[0]["wire"].get("tx_id")!=tx or int(h["transactions"][tx]["generation"])<28): return deny("A10B_REPLAY_BINDING")
    return h
func _a10b_row(c: Dictionary) -> Dictionary:
    if c.is_empty(): return {}
    var cfg: Dictionary=_a10b_catalog.call("config","Cards",int(c["m_card_id"]))
    var desc: Dictionary=_a10b_catalog.call("config","CardDesc",int(c["m_card_id"]))
    var lv: int=int(c["m_level"])
    if cfg.is_empty() or desc.is_empty() or lv<1 or lv>int(cfg.get("level_max",0)): return {}
    var slots: Array=[];var gear: Dictionary={}
    for i in range(6):
        var rule: Dictionary=desc.get("slotList",{}).get("$n:"+str(i+1),{})
        if not rule.is_empty(): slots.append(rule)
        else: break
    if slots.size()!=6: return {}
    for s in c["m_slots"]:
        var pos: int=int(s["m_slot_idx"]);var f: Dictionary=s["m_fabao"]
        var fc: Dictionary=_a10b_catalog.call("config","Fabaos",int(f["m_fabao_id"]))
        if pos<0 or pos>=slots.size() or gear.has(pos) or lv<int(slots[pos]["level_req"]) or fc.is_empty() or int(f["m_level"])<1 or int(f["m_level"])>int(fc.get("lvlimit",0)): return {}
        gear[pos]={"config":fc,"instance_id":int(f["m_fabao_inst_id"])}
    return {"iid":int(c["m_card_inst_id"]),"level":lv,"slots":slots,"gear":gear}
func _a10b_location(state: Dictionary,iid: int) -> Dictionary:
    for i in range(state["bag"].size()):
        var f: Dictionary=state["bag"][i]
        if int(f["m_fabao_inst_id"])==iid: return {"host":0,"pos":-1,"idx":i,"gear":f}
    for c in state["cards"]:
        for i in range(c["m_slots"].size()):
            var s: Dictionary=c["m_slots"][i];var f: Dictionary=s["m_fabao"]
            if int(f["m_fabao_inst_id"])==iid: return {"host":int(c["m_card_inst_id"]),"pos":int(s["m_slot_idx"]),"idx":i,"gear":f}
    return {}
# Local policy: source list/drag gate and transient capacity (append before removal).
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a10b_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A10B_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or not _shape(ops[0],["kind","route","wire"]): return deny("A10B_SCOPE")
    var w: Variant=ops[0].get("wire");var route: Variant=ops[0].get("route")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_") or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("ack")!=null: return deny("A10B_ACK")
    var code: int=0
    if _integer(w.get("request_code"),1056,1057) or _integer(w.get("request_code"),1077,1077): code=int(w["request_code"])
    var schemas: Dictionary={1056:{"m_card_inst_id":"UINT","m_fabao_inst_id":"UINT","m_from_card_inst_id":"UINT","m_from_card":"BOOL","m_slot_idx":"UCHAR"},1057:{"m_card_inst_id":"UINT","m_slot_idx":"UCHAR"},1077:{"m_card_inst_id":"UINT"}}
    if not schemas.has(code): return deny("A10B_REQUEST")
    var body: Variant=_decode_typed(schemas[code],w.get("body"))
    if not body is Dictionary: return deny("A10B_BODY")
    var next: Dictionary=state.duplicate(true);var iid: int=int(body["m_card_inst_id"])
    var target: Dictionary=_a10_card(next,iid);var row: Dictionary=_a10b_row(target)
    if row.is_empty(): return deny("A10B_TARGET")
    var pos: int=int(body.get("m_slot_idx",-1));var cap: int=int(next["capacity"]["m_num_fabao_slots"]);var events: Array=[]
    if code==1077:
        if route!="all" or A10B_Rules.unequip_all(row,true).get("status")!="PREVIEW_ONLY": return deny("A10B_ALL_RULE")
        var result: Dictionary=preview_unload(next,iid)
        if not result.get("ok",false): return result
        next=result["state"];events=result["event_intents"]
    elif code==1057:
        if route!="single" or A10B_Rules.unequip(row,pos).get("status")!="PREVIEW_ONLY": return deny("A10B_SINGLE_RULE")
        if next["bag"].size()>=cap: return deny("A10B_CAPACITY")
        var idx: int=_a10_slot(target,pos)
        var f: Dictionary=target["m_slots"][idx]["m_fabao"]
        target["m_slots"].remove_at(idx);next["bag"].append(f);events=["Event_FabaoList_Changed","Event_Card_Changed"]
    else:
        var fid: int=int(body["m_fabao_inst_id"]);var loc: Dictionary=_a10b_location(next,fid)
        if loc.is_empty(): return deny("A10B_UNKNOWN_GEAR")
        var host: int=int(loc["host"]);var source_pos: int=int(loc["pos"])
        if host!=int(body["m_from_card_inst_id"]) or (host>0)!=body["m_from_card"]: return deny("A10B_OWNER")
        var incoming: Dictionary=loc["gear"]
        var fc: Dictionary=_a10b_catalog.call("config","Fabaos",int(incoming["m_fabao_id"]))
        if fc.is_empty() or int(incoming["m_level"])<1 or int(incoming["m_level"])>int(fc.get("lvlimit",0)): return deny("A10B_GEAR_CONFIG")
        if host>0 and _a10b_row(_a10_card(next,host)).is_empty(): return deny("A10B_SOURCE")
        var decision: Dictionary={}
        if route=="list": decision=A10B_Rules.equip(row,pos,{"m_fabao_inst_id":fid,"m_fabao_id":int(incoming["m_fabao_id"]),"m_host":host})
        elif route=="drag" and host==iid: decision=A10B_Rules.drag(row,source_pos,pos,Vector2(10,0))
        if decision.get("status")!="PREVIEW_ONLY" or not _same(decision.get("packet",{}),body): return deny("A10B_WEAR_RULE")
        var dest_idx: int=_a10_slot(target,pos);var displaced: Dictionary={}
        if dest_idx>=0:
            if next["bag"].size()>=cap: return deny("A10B_CAPACITY")
            displaced=target["m_slots"][dest_idx]["m_fabao"]
            target["m_slots"].remove_at(dest_idx);next["bag"].append(displaced);events.append("Event_FabaoList_Changed")
        if host>0:
            var origin: Dictionary=_a10_card(next,host);var source_idx: int=_a10_slot(origin,source_pos)
            if source_idx<0 or int(origin["m_slots"][source_idx]["m_fabao"]["m_fabao_inst_id"])!=fid: return deny("A10B_SOURCE_CHANGED")
            origin["m_slots"].remove_at(source_idx)
            target["m_slots"].append({"m_slot_idx":pos,"m_fabao":incoming})
            if host==iid and not displaced.is_empty():
                target["m_slots"].append({"m_slot_idx":source_pos,"m_fabao":displaced});next["bag"].pop_back();events.append("Event_FabaoList_Changed")
        else:
            target["m_slots"].append({"m_slot_idx":pos,"m_fabao":incoming});next["bag"].remove_at(int(loc["idx"]));events.append("Event_FabaoList_Changed")
        events.append("Event_Card_Changed")
    if not valid_state(next): return deny("A10B_POST_STATE")
    return {"ok":true,"state":next,"event_intents":events,"published":false}
