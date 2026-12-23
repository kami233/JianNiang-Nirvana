extends "res://scripts/original_brain/original_login_snapshot_store_stage91a3b.gd"
# Local paired-evidence admission, NOT the original server transaction protocol.
# The receipt alone is a preview; never persist sparse cards or infer book bytes.
const PAIR_KIND="A3C_REWARD_LOGIN_PAIR_V1"
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A3C_EXPLICIT_TEST")=="1" and super.attach(path)
func pair_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==PAIR_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if pair_op(ops) and (not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id): return deny("A3C_TX_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var v: Dictionary=super.load_latest()
    if not v.get("ok",false): return v
    for tx in v["transactions"]:
        var ops: Array=v["transactions"][tx]["ops"]
        if pair_op(ops) and ops[0]["wire"].get("tx_id")!=tx: return deny("A3C_REPLAY_TX_BINDING")
    return v
func preview_receipt(state: Dictionary,w: Variant) -> Dictionary:
    if OS.get_environment("JN_O11A3C_EXPLICIT_TEST")!="1" or not valid_state(state): return deny("A3C_SCOPE")
    if not _shape(w,["tx_id","request","dest","packet","response","body"]) or not _tx_valid(w.get("tx_id")) or not _integer(w.get("request"),1383,1383) or not _integer(w.get("response"),9002013,9002013) or not _integer(w.get("dest"),122,122) or not _shape(w.get("packet"),["m_guide_id"]) or not _integer(w["packet"].get("m_guide_id"),2,2) or not _shape(w.get("body"),["m_gain_items"]) or not w["body"]["m_gain_items"] is Array: return deny("A3C_RECEIPT_SHAPE")
    var rows: Array=w["body"]["m_gain_items"]
    if rows.size()!=3: return deny("A3C_FIXTURE_COUNT")
    var assets: Array=[]
    var stack: Array=[]
    var plans: Array=[]
    for i in range(3):
        var r: Variant=rows[i]
        if not _shape(r,["m_type","m_item_id","m_item_inst_id","m_level"]) or not _integer(r.get("m_type"),i,i) or not _integer(r.get("m_level"),1,1): return deny("A3C_RECEIPT_ROW")
        if i==2:
            if not _integer(r.get("m_item_id"),8001,8001) or not _integer(r.get("m_item_inst_id"),2,2): return deny("A3C_STACK_FIXTURE")
            stack.append(r.duplicate(true))
        else:
            var cfg: int=156502004 if i==0 else 221111001
            var iid: int=904 if i==0 else 706
            if not _integer(r.get("m_item_id"),cfg,cfg) or not _integer(r.get("m_item_inst_id"),iid,iid): return deny("A3C_ASSET_FIXTURE")
            var plan: Dictionary=acquisition_plan(state,r)
            if not plan.get("ok",false) or plan.get("commit_allowed",true) or plan.get("source_warning",true): return deny("A3C_SOURCE_PREVIEW")
            plans.append(plan)
            assets.append(r.duplicate(true))
    # A2 owns the ordinary stack calculation. No rewards published here.
    var partial: Dictionary=w.duplicate(true)
    partial["body"]["m_gain_items"]=stack
    var p: Dictionary=super._derive(state,[{"kind":A2_KIND,"wire":partial}])
    if not p.get("ok",false): return p
    return {"ok":true,"commit_allowed":false,"awaiting_full_snapshot":true,"assets":assets,"source_plans":plans,"resource_projection":p["state"],"resource_event_intents":p["event_intents"],"published":false}
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not pair_op(ops): return super._derive(state,ops)
    if not _shape(ops[0],["kind","wire"]): return deny("A3C_OP")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","receipt","snapshot"]) or not _tx_valid(w.get("tx_id")) or not w.get("receipt") is Dictionary or w["receipt"].get("tx_id")!=w["tx_id"]: return deny("A3C_PAIR_BINDING")
    var p: Dictionary=preview_receipt(state,w["receipt"])
    if not p.get("ok",false): return p
    var snap: Variant=w.get("snapshot")
    if not _shape(snap,["request_code","response_code","dest","body"]) or not _integer(snap.get("request_code"),1050,1050) or not _integer(snap.get("response_code"),9002001,9002001) or not _integer(snap.get("dest"),122,122): return deny("A3C_LOGIN_PROTOCOL")
    var packet: Variant=_decode_typed(PacketPort.PACKET_SCHEMA,snap.get("body"))
    if not packet is Dictionary or packet.get("m_MyId")!=123 or int(state["packet_context"]["m_MyId"])!=123: return deny("A3C_LOGIN_ACCOUNT_OR_SHAPE")
    var next: Dictionary=state_from_packet(packet,123)
    if next.is_empty() or not _same(packet_from_state(next),packet): return deny("A3C_LOGIN_ROUNDTRIP")
    if next["cards"].size()!=state["cards"].size()+1 or next["bag"].size()!=state["bag"].size()+1: return deny("A3C_EXACT_ASSET_COUNT")
    var card: Dictionary=next["cards"][-1]
    var gear: Dictionary=next["bag"][-1]
    var cr: Dictionary=p["assets"][0]
    var gr: Dictionary=p["assets"][1]
    if card["m_card_inst_id"]!=int(cr["m_item_inst_id"]) or card["m_card_id"]!=int(cr["m_item_id"]) or card["m_level"]!=int(cr["m_level"]) or not card["m_slots"].is_empty(): return deny("A3C_CARD_CORRELATION")
    if gear["m_fabao_inst_id"]!=int(gr["m_item_inst_id"]) or gear["m_fabao_id"]!=int(gr["m_item_id"]) or gear["m_level"]!=int(gr["m_level"]): return deny("A3C_GEAR_CORRELATION")
    var expect: Dictionary=p["resource_projection"].duplicate(true)
    expect["cards"].append(card.duplicate(true));expect["bag"].append(gear.duplicate(true))
    # Only raw book fields from the complete response, never inverse-encode a runtime book.
    for key in BOOK_FIELDS: expect["packet_context"][key]=next["packet_context"][key]
    if not _same(expect,next): return deny("A3C_UNRELATED_OR_RESOURCE_DELTA")
    if next["cards"].size()>int(next["capacity"]["m_num_card_slots"]) or next["bag"].size()>int(next["capacity"]["m_num_fabao_slots"]): return deny("A3C_CAPACITY")
    # One paired local snapshot publication; no real GainItem events or callbacks.
    return {"ok":true,"state":next,"event_intents":[],"published":false}
