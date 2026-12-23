extends "res://scripts/original_brain/original_a10_equipment_matrix_store_stage91a10.gd"
# 1077: source reverse ARRAY order, not numeric slot order. Local capacity policy is separate from Lua warning-only AddFabao.
const A10A_KIND="A10A_MULTI_UNLOAD_ACK_V1"
const A10A_TX="A10A_UNLOAD_901_REVERSE"
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A10A_EXPLICIT_TEST")=="1" and super.attach(path)
func a10a_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A10A_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a10a_op(ops):
        if tx_id!=A10A_TX or not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id: return deny("A10A_TX_BINDING")
        var head: Dictionary=load_latest()
        if not head.get("ok",false): return head
        if not head["transactions"].has(tx_id) and int(head["generation"])!=26: return deny("A10A_GENERATION_ORDER")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var ops: Array=h["transactions"][tx]["ops"]
        if a10a_op(ops) and (tx!=A10A_TX or ops[0]["wire"].get("tx_id")!=tx or int(h["transactions"][tx]["generation"])!=27): return deny("A10A_REPLAY_BINDING")
    return h
func unload_capacity(bag_count: int,slot_count: int,capacity: int) -> bool:
    return bag_count>=0 and slot_count>0 and capacity>=bag_count and slot_count<=capacity-bag_count
# Pure projection of a validated state. No writes, no Master calls.
func preview_unload(state: Dictionary,iid: int) -> Dictionary:
    var next: Dictionary=state.duplicate(true)
    var card: Dictionary=_a10_card(next,iid)
    if card.is_empty() or card["m_slots"].is_empty(): return deny("A10A_EMPTY")
    if not unload_capacity(next["bag"].size(),card["m_slots"].size(),int(next["capacity"]["m_num_fabao_slots"])): return deny("A10A_CAPACITY")
    var events: Array=[]
    var moved: Array=[]
    for i in range(card["m_slots"].size()-1,-1,-1):
        var gear: Dictionary=card["m_slots"][i]["m_fabao"]
        moved.append(int(gear["m_fabao_inst_id"]))
        card["m_slots"].remove_at(i)
        next["bag"].append(gear)
        events.append("Event_FabaoList_Changed")
    events.append("Event_Card_Changed")
    return {"ok":true,"state":next,"event_intents":events,"moved":moved}
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a10a_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A10A_EXPLICIT_TEST")!="1" or not valid_state(state) or not _shape(ops[0],["kind","wire"]): return deny("A10A_SCOPE")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or w.get("tx_id")!=A10A_TX or not _integer(w.get("request_code"),1077,1077) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("ack")!=null: return deny("A10A_ACK")
    var body: Variant=_decode_typed({"m_card_inst_id":"UINT"},w.get("body"))
    if not body is Dictionary or body["m_card_inst_id"]!=901: return deny("A10A_BODY")
    var card: Dictionary=_a10_card(state,901)
    if card.is_empty() or int(card["m_card_id"])!=156502004 or int(card["m_level"])!=30 or int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])!=12 or not _same(state["forms"],[_a8_form(2),{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":904}]}]): return deny("A10A_HEAD")
    if not _same(_a8_bag_ids(state),[704,705,706,702]) or not _same(_a10_slots(card),[[5,703],[0,701]]): return deny("A10A_OWNERS")
    var result: Dictionary=preview_unload(state,901)
    if not result.get("ok",false): return result
    if not valid_state(result["state"]) or not _same(result["moved"],[701,703]) or not _same(_a8_bag_ids(result["state"]),[704,705,706,702,701,703]): return deny("A10A_POST_STATE")
    return {"ok":true,"state":result["state"],"event_intents":result["event_intents"],"published":false}
