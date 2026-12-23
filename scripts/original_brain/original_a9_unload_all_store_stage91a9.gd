extends "res://scripts/original_brain/original_a8_form_equipment_store_stage91a8.gd"
# One source 1077 ACK for the single equipped asset on the synthetic card 901.
const A9_KIND="A9_UNLOAD_ALL_ACK_V1"
const A9_TX="A9_UNLOAD_ALL_901"
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A9_EXPLICIT_TEST")=="1" and super.attach(path)
func a9_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A9_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a9_op(ops) and (tx_id!=A9_TX or not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id): return deny("A9_TX_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var ops: Array=h["transactions"][tx]["ops"]
        if a9_op(ops) and (tx!=A9_TX or ops[0]["wire"].get("tx_id")!=tx): return deny("A9_REPLAY_TX_BINDING")
    return h
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a9_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A9_EXPLICIT_TEST")!="1" or not valid_state(state) or not _shape(ops[0],["kind","wire"]): return deny("A9_SCOPE")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or w.get("tx_id")!=A9_TX or not _integer(w.get("request_code"),1077,1077) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("ack")!=null: return deny("A9_ACK")
    var body: Variant=_decode_typed({"m_card_inst_id":"UINT"},w.get("body"))
    if not body is Dictionary or body["m_card_inst_id"]!=901: return deny("A9_BODY")
    if int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])!=12 or not _same(state["forms"],[_a8_form(2),{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":904}]}]) or _a8_bag_ids(state)!=[703,704,705,706,701]: return deny("A9_HEAD_SCOPE")
    if state["bag"].size()>=int(state["capacity"]["m_num_fabao_slots"]): return deny("A9_CAPACITY")
    var next: Dictionary=state.duplicate(true)
    var card: Dictionary={}
    for c in next["cards"]:
        if int(c["m_card_inst_id"])==901: card=c
    if card.is_empty() or int(card["m_card_id"])!=156502004 or int(card["m_level"])!=30 or card["m_slots"].size()!=1: return deny("A9_CARD")
    var slot: Dictionary=card["m_slots"][0]
    if int(slot["m_slot_idx"])!=0 or int(slot["m_fabao"]["m_fabao_inst_id"])!=702 or int(slot["m_fabao"]["m_fabao_id"])!=231111001: return deny("A9_GEAR")
    # Source DelAllFabaosFromCard iterates slots in reverse and appends to bag.
    card["m_slots"].clear();next["bag"].append(slot["m_fabao"])
    if not valid_state(next): return deny("A9_STATE")
    return {"ok":true,"state":next,"event_intents":["Event_FabaoList_Changed","Event_Card_Changed"],"published":false}
