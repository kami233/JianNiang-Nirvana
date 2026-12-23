extends "res://scripts/original_brain/original_a7_formation_snapshot_store_stage91a7.gd"
# Narrow synthetic successful-ack replay, not a server implementation or real transport.
const A8_KIND="A8_FORM_EQUIPMENT_ACK_V1"
const A8_FORM_TX="A8_FORM_902_TO_2"
const A8_EQUIP_TX="A8_EQUIP_701_905"
const A8_UNEQUIP_TX="A8_UNEQUIP_701_905"
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A8_EXPLICIT_TEST")=="1" and super.attach(path)
func a8_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A8_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a8_op(ops) and (not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id): return deny("A8_TX_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var ops: Array=h["transactions"][tx]["ops"]
        if a8_op(ops) and ops[0]["wire"].get("tx_id")!=tx: return deny("A8_REPLAY_TX_BINDING")
    return h
func _a8_form(pos: int) -> Dictionary:
    return {"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901},{"m_pos":pos,"m_card_inst_id":902}]}
func _a8_bag_ids(state: Dictionary) -> Array:
    var ids: Array=[]
    for g in state["bag"]: ids.append(int(g["m_fabao_inst_id"]))
    return ids
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a8_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A8_EXPLICIT_TEST")!="1" or not valid_state(state) or not _shape(ops[0],["kind","wire"]): return deny("A8_SCOPE")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or not _integer(w.get("dest"),122,122) or not _integer(w.get("response_code"),1,1) or w.get("ack")!=null or not _tx_valid(w.get("tx_id")): return deny("A8_ACK")
    if not _integer(w.get("request_code"),1054,1057): return deny("A8_REQUEST")
    if int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])!=12 or state["forms"].size()!=2 or not _same(state["forms"][1],{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":904}]}): return deny("A8_ACCOUNT_PAIR")
    var next: Dictionary=state.duplicate(true)
    var body: Variant=w["body"]
    var schemas: Dictionary={1054:{"m_form":{"m_form_idx":"UCHAR","m_slots":[{"m_pos":"UCHAR","m_card_inst_id":"UINT"}]}},1056:{"m_card_inst_id":"UINT","m_fabao_inst_id":"UINT","m_from_card_inst_id":"UINT","m_from_card":"BOOL","m_slot_idx":"UCHAR"},1057:{"m_card_inst_id":"UINT","m_slot_idx":"UCHAR"}}
    if not schemas.has(int(w["request_code"])): return deny("A8_REQUEST_SCOPE")
    body=_decode_typed(schemas[int(w["request_code"])],body)
    if not body is Dictionary: return deny("A8_BODY_TYPE")
    var events: Array=[]
    var card: Dictionary={}
    for c in next["cards"]:
        if int(c["m_card_inst_id"])==905: card=c
    if card.is_empty() or int(card["m_card_id"])!=156502004 or int(card["m_level"])!=1: return deny("A8_CARD_SCOPE")
    match int(w["request_code"]):
        1054:
            if w["tx_id"]!=A8_FORM_TX or not _same(state["forms"][0],_a8_form(1)) or not _same(body,{"m_form":_a8_form(2)}) or not card["m_slots"].is_empty() or _a8_bag_ids(state)!=[701,703,704,705,706]: return deny("A8_FORM_SCOPE")
            # Restrict to known pair, same members, visible attack position 2; no implicit global form count.
            next["forms"][0]=_a8_form(2)
            events=["Event_Form_Changed"]
        1056:
            if w["tx_id"]!=A8_EQUIP_TX or not _same(state["forms"][0],_a8_form(2)) or not _same(body,{"m_card_inst_id":905,"m_fabao_inst_id":701,"m_from_card_inst_id":0,"m_from_card":false,"m_slot_idx":0}) or not card["m_slots"].is_empty() or _a8_bag_ids(state)!=[701,703,704,705,706]: return deny("A8_EQUIP_SCOPE")
            var gear: Dictionary=next["bag"][0]
            if int(gear["m_fabao_id"])!=221111001 or int(gear["m_level"])!=6: return deny("A8_GEAR_SCOPE")
            next["bag"].remove_at(0)
            card["m_slots"].append({"m_slot_idx":0,"m_fabao":gear})
            events=["Event_FabaoList_Changed","Event_Card_Changed"]
        1057:
            if w["tx_id"]!=A8_UNEQUIP_TX or not _same(state["forms"][0],_a8_form(2)) or not _same(body,{"m_card_inst_id":905,"m_slot_idx":0}) or card["m_slots"].size()!=1 or _a8_bag_ids(state)!=[703,704,705,706]: return deny("A8_UNEQUIP_SCOPE")
            var slot: Dictionary=card["m_slots"][0]
            if int(slot["m_slot_idx"])!=0 or int(slot["m_fabao"]["m_fabao_inst_id"])!=701 or int(slot["m_fabao"]["m_fabao_id"])!=221111001 or next["bag"].size()>=int(next["capacity"]["m_num_fabao_slots"]): return deny("A8_UNEQUIP_OWNER")
            card["m_slots"].clear()
            next["bag"].append(slot["m_fabao"])
            # SCFabao.AddFabao also invokes unresolved SCBook.SetFabaoState. No guessed packed book write.
            events=["Event_FabaoList_Changed","Event_Card_Changed"]
        _: return deny("A8_REQUEST_SCOPE")
    if not valid_state(next) or not _same(next["packet_context"],state["packet_context"]): return deny("A8_POST_STATE")
    return {"ok":true,"state":next,"event_intents":events,"published":false}
