extends "res://scripts/original_brain/original_a9_unload_all_store_stage91a9.gd"
const A9A_KIND="A9A_EQUIP_ACK_V1"
const A9A_TX="A9A_EQUIP_702_901"
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A9A_EXPLICIT_TEST")=="1" and super.attach(path)
func a9a_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A9A_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a9a_op(ops) and (tx_id!=A9A_TX or not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id): return deny("A9A_TX_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var ops: Array=h["transactions"][tx]["ops"]
        if a9a_op(ops) and (tx!=A9A_TX or ops[0]["wire"].get("tx_id")!=tx): return deny("A9A_REPLAY_TX_BINDING")
    return h
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a9a_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A9A_EXPLICIT_TEST")!="1" or not valid_state(state) or not _shape(ops[0],["kind","wire"]): return deny("A9A_SCOPE")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or w.get("tx_id")!=A9A_TX or not _integer(w.get("request_code"),1056,1056) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("ack")!=null: return deny("A9A_ACK")
    var body: Variant=_decode_typed({"m_card_inst_id":"UINT","m_fabao_inst_id":"UINT","m_from_card_inst_id":"UINT","m_from_card":"BOOL","m_slot_idx":"UCHAR"},w.get("body"))
    if not _same(body,{"m_card_inst_id":901,"m_fabao_inst_id":702,"m_from_card_inst_id":0,"m_from_card":false,"m_slot_idx":0}): return deny("A9A_BODY")
    if int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])!=12 or not _same(state["forms"],[_a8_form(2),{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":904}]}]) or _a8_bag_ids(state)!=[703,704,705,706,701,702]: return deny("A9A_HEAD_SCOPE")
    var next: Dictionary=state.duplicate(true)
    var card: Dictionary={}
    for c in next["cards"]:
        if int(c["m_card_inst_id"])==901: card=c
    if card.is_empty() or int(card["m_card_id"])!=156502004 or int(card["m_level"])!=30 or not card["m_slots"].is_empty(): return deny("A9A_CARD")
    var gear: Dictionary=next["bag"][-1]
    if int(gear["m_fabao_id"])!=231111001 or int(gear["m_fabao_inst_id"])!=702 or int(gear["m_level"])!=6: return deny("A9A_GEAR")
    next["bag"].pop_back();card["m_slots"].append({"m_slot_idx":0,"m_fabao":gear})
    if not valid_state(next): return deny("A9A_STATE")
    return {"ok":true,"state":next,"event_intents":["Event_FabaoList_Changed","Event_Card_Changed"],"published":false}
