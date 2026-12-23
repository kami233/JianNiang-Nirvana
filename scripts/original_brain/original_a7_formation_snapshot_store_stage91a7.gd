extends "res://scripts/original_brain/original_signin_card_reward_store_stage91a4.gd"
# Narrow synthetic 1050/9002001 admission, not SSSetForm or a real login policy.
const A7_KIND="A7_FORM_SUPPORT_SNAPSHOT_V1"
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A7_EXPLICIT_TEST")=="1" and super.attach(path)
func a7_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A7_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a7_op(ops) and (not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id): return deny("A7_TX_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var v: Dictionary=super.load_latest()
    if not v.get("ok",false): return v
    for tx in v["transactions"]:
        var ops: Array=v["transactions"][tx]["ops"]
        if a7_op(ops) and ops[0]["wire"].get("tx_id")!=tx: return deny("A7_REPLAY_TX_BINDING")
    return v
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a7_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A7_EXPLICIT_TEST")!="1" or not valid_state(state) or not _shape(ops[0],["kind","wire"]): return deny("A7_SCOPE")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body"]) or not _tx_valid(w.get("tx_id")) or not _integer(w.get("request_code"),1050,1050) or not _integer(w.get("response_code"),9002001,9002001) or not _integer(w.get("dest"),122,122): return deny("A7_PROTOCOL")
    var packet: Variant=_decode_typed(PacketPort.PACKET_SCHEMA,w.get("body"))
    if not packet is Dictionary or packet.get("m_MyId")!=123 or int(state["packet_context"]["m_MyId"])!=123: return deny("A7_ACCOUNT_OR_PACKET")
    var next: Dictionary=state_from_packet(packet,123)
    if next.is_empty() or not _same(packet_from_state(next),packet): return deny("A7_ROUNDTRIP")
    var main_form: Dictionary={"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901},{"m_pos":1,"m_card_inst_id":902}]}
    if not _same(state["forms"],[main_form]): return deny("A7_PRIOR_CONTEXT")
    var forms: Array=next["forms"]
    if forms.size()!=2 or not _same(forms[0],main_form) or int(forms[1]["m_form_idx"])!=8: return deny("A7_EXPLICIT_PAIR")
    var support: Array=forms[1]["m_slots"]
    if not support.is_empty() and not _same(support,[{"m_pos":0,"m_card_inst_id":904}]): return deny("A7_SUPPORT_FIXTURE_SCOPE")
    var expect: Dictionary=state.duplicate(true);expect["forms"]=forms.duplicate(true)
    if not _same(expect,next): return deny("A7_UNRELATED_STATE")
    return {"ok":true,"state":next,"event_intents":[],"published":false}
