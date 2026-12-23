extends "res://scripts/original_brain/original_card_sync_store_stage91a3a.gd"
# A3B: decoded complete 1050/9002001 synthetic response, NOT a binary decoder
# or reward writer. No inverse book encoding; raw packet bytes are authoritative
# only within this explicitly isolated test ledger.
const LOGIN_KIND="A3B_DECODED_LOGIN_SNAPSHOT_V1"
const BOOK_FIELDS=["m_card_book","m_fabao_book","m_cardbook_damagestatus","m_first_card_id","m_first_fabao_id"]
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A3B_EXPLICIT_TEST")=="1" and super.attach(path)
func login_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==LOGIN_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if login_op(ops) and (not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id): return deny("A3B_TX_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var v: Dictionary=super.load_latest()
    if not v.get("ok",false): return v
    for tx in v["transactions"]:
        var ops: Array=v["transactions"][tx]["ops"]
        if login_op(ops) and ops[0]["wire"].get("tx_id")!=tx: return deny("A3B_REPLAY_TX_BINDING")
    return v
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not login_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A3B_EXPLICIT_TEST")!="1" or not valid_state(state) or not _shape(ops[0],["kind","wire"]): return deny("A3B_SCOPE")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body"]) or not _tx_valid(w.get("tx_id")) or not _integer(w.get("request_code"),1050,1050) or not _integer(w.get("response_code"),9002001,9002001) or not _integer(w.get("dest"),122,122): return deny("A3B_PROTOCOL")
    # Replay JSON may contain floats: only exact source-domain integers allowed.
    var packet: Variant=_decode_typed(PacketPort.PACKET_SCHEMA,w.get("body"))
    if not packet is Dictionary or packet.get("m_MyId")!=123 or int(state["packet_context"]["m_MyId"])!=123: return deny("A3B_PACKET_SHAPE_OR_ACCOUNT")
    var next: Dictionary=state_from_packet(packet,123)
    if next.is_empty() or not _same(packet_from_state(next),packet): return deny("A3B_PACKET_ROUNDTRIP")
    # Narrow local test admission: append exactly one card and one bag gear;
    # keep old rows and all non-book context unchanged. Not original server policy.
    if next["cards"].size()!=state["cards"].size()+1 or next["bag"].size()!=state["bag"].size()+1: return deny("A3B_APPEND_SCOPE")
    var expect: Dictionary=state.duplicate(true)
    expect["cards"].append(next["cards"][-1].duplicate(true))
    expect["bag"].append(next["bag"][-1].duplicate(true))
    for key in BOOK_FIELDS: expect["packet_context"][key]=next["packet_context"][key]
    if not _same(expect,next): return deny("A3B_UNRELATED_STATE_CHANGED")
    if next["cards"][-1]["m_card_inst_id"]!=903 or next["cards"][-1]["m_card_id"]!=156502004 or not next["cards"][-1]["m_slots"].is_empty() or next["bag"][-1]["m_fabao_inst_id"]!=705 or next["bag"][-1]["m_fabao_id"]!=221111001: return deny("A3B_TEST_FIXTURE_ONLY")
    if next["cards"].size()>int(next["capacity"]["m_num_card_slots"]) or next["bag"].size()>int(next["capacity"]["m_num_fabao_slots"]): return deny("A3B_LOCAL_CAPACITY")
    # Snapshot reassembly emits its own private startup events. No GainItem
    # events are invented or replayed from the historical reward response.
    return {"ok":true,"state":next,"event_intents":[],"published":false}
