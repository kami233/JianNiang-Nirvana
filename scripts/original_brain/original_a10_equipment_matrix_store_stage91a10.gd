extends "res://scripts/original_brain/original_a9a_wearing_store_stage91a9a.gd"
# Exact, test-only 1056 matrix; no transport or packed book authorization.
const A10_KIND="A10_EQUIP_MATRIX_ACK_V1"
const A10_PLAN=[{"gen":19,"name":"REPLACE_BAG","tx":"A10_REPLACE_BAG","body":{"m_card_inst_id":901,"m_slot_idx":0,"m_fabao_inst_id":701,"m_from_card_inst_id":0,"m_from_card":false},"origin":-1,"old":702,"bag":[703,704,705,706,702],"slots901":[[0,701]],"slots905":[],"events":["Event_FabaoList_Changed","Event_FabaoList_Changed","Event_Card_Changed"]},{"gen":20,"name":"MOVE_SAME_EMPTY","tx":"A10_MOVE_SAME_EMPTY","body":{"m_card_inst_id":901,"m_slot_idx":2,"m_fabao_inst_id":701,"m_from_card_inst_id":901,"m_from_card":true},"origin":0,"old":0,"bag":[703,704,705,706,702],"slots901":[[2,701]],"slots905":[],"events":["Event_Card_Changed"]},{"gen":21,"name":"ADD_ASSISTANT","tx":"A10_ADD_ASSISTANT","body":{"m_card_inst_id":901,"m_slot_idx":5,"m_fabao_inst_id":703,"m_from_card_inst_id":0,"m_from_card":false},"origin":-1,"old":0,"bag":[704,705,706,702],"slots901":[[2,701],[5,703]],"slots905":[],"events":["Event_FabaoList_Changed","Event_Card_Changed"]},{"gen":22,"name":"SWAP_SAME_LIST","tx":"A10_SWAP_SAME_LIST","body":{"m_card_inst_id":901,"m_slot_idx":5,"m_fabao_inst_id":701,"m_from_card_inst_id":901,"m_from_card":true},"origin":2,"old":703,"bag":[704,705,706,702],"slots901":[[5,701],[2,703]],"slots905":[],"events":["Event_FabaoList_Changed","Event_FabaoList_Changed","Event_Card_Changed"]},{"gen":23,"name":"SWAP_BACK_LIST","tx":"A10_SWAP_BACK_LIST","body":{"m_card_inst_id":901,"m_slot_idx":2,"m_fabao_inst_id":701,"m_from_card_inst_id":901,"m_from_card":true},"origin":5,"old":703,"bag":[704,705,706,702],"slots901":[[2,701],[5,703]],"slots905":[],"events":["Event_FabaoList_Changed","Event_FabaoList_Changed","Event_Card_Changed"]},{"gen":24,"name":"CROSS_EMPTY","tx":"A10_CROSS_EMPTY","body":{"m_card_inst_id":905,"m_slot_idx":0,"m_fabao_inst_id":701,"m_from_card_inst_id":901,"m_from_card":true},"origin":2,"old":0,"bag":[704,705,706,702],"slots901":[[5,703]],"slots905":[[0,701]],"events":["Event_Card_Changed"]},{"gen":25,"name":"REARM_BLUE","tx":"A10_REARM_BLUE","body":{"m_card_inst_id":901,"m_slot_idx":0,"m_fabao_inst_id":702,"m_from_card_inst_id":0,"m_from_card":false},"origin":-1,"old":0,"bag":[704,705,706],"slots901":[[5,703],[0,702]],"slots905":[[0,701]],"events":["Event_FabaoList_Changed","Event_Card_Changed"]},{"gen":26,"name":"CROSS_REPLACE","tx":"A10_CROSS_REPLACE","body":{"m_card_inst_id":901,"m_slot_idx":0,"m_fabao_inst_id":701,"m_from_card_inst_id":905,"m_from_card":true},"origin":0,"old":702,"bag":[704,705,706,702],"slots901":[[5,703],[0,701]],"slots905":[],"events":["Event_FabaoList_Changed","Event_Card_Changed"]}]
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A10_EXPLICIT_TEST")=="1" and super.attach(path)
func a10_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A10_KIND
func a10_plan(tx: String) -> Dictionary:
    for p in A10_PLAN:
        if p["tx"]==tx: return p.duplicate(true)
    return {}
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a10_op(ops) and (not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id or a10_plan(tx_id).is_empty()): return deny("A10_TX_BINDING")
    if a10_op(ops):
        var head: Dictionary=load_latest()
        if not head.get("ok",false): return head
        if not head["transactions"].has(tx_id) and int(head["generation"])!=int(a10_plan(tx_id)["gen"])-1: return deny("A10_GENERATION_ORDER")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var ops: Array=h["transactions"][tx]["ops"]
        if a10_op(ops):
            var p: Dictionary=a10_plan(str(tx))
            if p.is_empty() or ops[0]["wire"].get("tx_id")!=tx or int(h["transactions"][tx]["generation"])!=int(p["gen"]): return deny("A10_REPLAY_BINDING")
    return h
func _a10_card(state: Dictionary,iid: int) -> Dictionary:
    for c in state["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func _a10_slot(card: Dictionary,pos: int) -> int:
    for i in range(card["m_slots"].size()):
        if int(card["m_slots"][i]["m_slot_idx"])==pos: return i
    return -1
func _a10_slots(card: Dictionary) -> Array:
    var result: Array=[]
    for slot in card["m_slots"]: result.append([int(slot["m_slot_idx"]),int(slot["m_fabao"]["m_fabao_inst_id"])])
    return result
func _a10_scope(state: Dictionary,p: Dictionary) -> bool:
    var a: Dictionary=_a10_card(state,901);var b: Dictionary=_a10_card(state,905)
    if a.is_empty() or b.is_empty() or int(a["m_card_id"])!=156502004 or int(b["m_card_id"])!=156502004 or int(a["m_level"])!=30 or int(b["m_level"])!=1: return false
    if int(state["packet_context"]["m_MyId"])!=123 or int(state["packet_context"]["m_level"])!=12 or not _same(state["forms"],[_a8_form(2),{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":904}]}]): return false
    var i: int=int(p["gen"])-19
    var prev: Dictionary={"bag":[703,704,705,706,701],"slots901":[[0,702]],"slots905":[]} if i==0 else A10_PLAN[i-1]
    return _same(_a8_bag_ids(state),prev["bag"]) and _same(_a10_slots(a),prev["slots901"]) and _same(_a10_slots(b),prev["slots905"])
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a10_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A10_EXPLICIT_TEST")!="1" or not valid_state(state) or not _shape(ops[0],["kind","wire"]): return deny("A10_SCOPE")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or not _integer(w.get("request_code"),1056,1056) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("ack")!=null or not _tx_valid(w.get("tx_id")): return deny("A10_ACK")
    var p: Dictionary=a10_plan(w["tx_id"])
    var body: Variant=_decode_typed({"m_card_inst_id":"UINT","m_fabao_inst_id":"UINT","m_from_card_inst_id":"UINT","m_from_card":"BOOL","m_slot_idx":"UCHAR"},w.get("body"))
    if p.is_empty() or not _same(body,p["body"]) or not _a10_scope(state,p): return deny("A10_PLAN_OR_HEAD")
    var next: Dictionary=state.duplicate(true)
    var target: Dictionary=_a10_card(next,int(body["m_card_inst_id"]));var host: int=int(body["m_from_card_inst_id"]);var pos: int=int(body["m_slot_idx"]);var iid: int=int(body["m_fabao_inst_id"])
    var dest_idx: int=_a10_slot(target,pos);var displaced: Dictionary={};var events: Array=[]
    if dest_idx>=0:
        displaced=target["m_slots"][dest_idx]["m_fabao"]
        if int(displaced["m_fabao_inst_id"])!=int(p["old"]) or int(displaced["m_fabao_inst_id"])==iid or next["bag"].size()>=int(next["capacity"]["m_num_fabao_slots"]): return deny("A10_TARGET")
        target["m_slots"].remove_at(dest_idx);next["bag"].append(displaced);events.append("Event_FabaoList_Changed")
    elif int(p["old"])!=0: return deny("A10_TARGET_MISSING")
    var incoming: Dictionary={}
    if host>0:
        var origin: Dictionary=_a10_card(next,host)
        var source_idx: int=_a10_slot(origin,int(p["origin"]))
        if source_idx<0: return deny("A10_SOURCE_SLOT")
        incoming=origin["m_slots"][source_idx]["m_fabao"]
        if int(incoming["m_fabao_inst_id"])!=iid: return deny("A10_SOURCE_INSTANCE")
        origin["m_slots"].remove_at(source_idx)
        target["m_slots"].append({"m_slot_idx":pos,"m_fabao":incoming})
        if host==int(body["m_card_inst_id"]) and not displaced.is_empty():
            target["m_slots"].append({"m_slot_idx":int(p["origin"]),"m_fabao":displaced});next["bag"].pop_back();events.append("Event_FabaoList_Changed")
    else:
        var bag_idx: int=-1
        for i in range(next["bag"].size()):
            if int(next["bag"][i]["m_fabao_inst_id"])==iid:
                bag_idx=i
                break
        if bag_idx<0: return deny("A10_BAG_SOURCE")
        incoming=next["bag"][bag_idx];target["m_slots"].append({"m_slot_idx":pos,"m_fabao":incoming});next["bag"].remove_at(bag_idx);events.append("Event_FabaoList_Changed")
    events.append("Event_Card_Changed")
    if not valid_state(next) or not _same(_a8_bag_ids(next),p["bag"]) or not _same(_a10_slots(_a10_card(next,901)),p["slots901"]) or not _same(_a10_slots(_a10_card(next,905)),p["slots905"]) or not _same(events,p["events"]): return deny("A10_POST_STATE")
    return {"ok":true,"state":next,"event_intents":events,"published":false}
