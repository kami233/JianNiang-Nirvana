extends "res://scripts/original_brain/original_acquisition_store_stage91a3.gd"
const SYNC_KIND="A3A_CARD_SYNC_NOTIFY_V1"
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A3A_EXPLICIT_TEST")=="1" and super.attach(path)
func sync_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==SYNC_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if sync_op(ops) and (not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id): return deny("A3A_TX_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var v: Dictionary=super.load_latest()
    if not v.get("ok",false): return v
    for tx in v["transactions"]:
        var ops: Array=v["transactions"][tx]["ops"]
        if sync_op(ops) and ops[0]["wire"].get("tx_id")!=tx: return deny("A3A_REPLAY_TX_BINDING")
    return v
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not sync_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A3A_EXPLICIT_TEST")!="1" or not valid_state(state) or not _shape(ops[0],["kind","wire"]): return deny("A3A_SCOPE_STATE")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","code","body"]) or not _tx_valid(w.get("tx_id")) or not _integer(w.get("code"),9003090,9003090) or not _shape(w.get("body"),["m_cards"]) or not w["body"]["m_cards"] is Array: return deny("A3A_NOTIFY_SHAPE")
    var rows: Array=w["body"]["m_cards"]
    if rows.is_empty() or rows.size()>128: return deny("A3A_LOCAL_BATCH_LIMIT")
    var next: Dictionary=state.duplicate(true)
    var events: Array=[]
    for r in rows:
        if not _shape(r,["m_card_inst_id","m_card_NowHp","m_NowDamagedState","m_NowMaxHp"]) or not _integer(r.get("m_card_inst_id"),1,4294967295) or not _integer(r.get("m_card_NowHp"),0,4294967295) or not _integer(r.get("m_NowDamagedState"),0,255) or not _integer(r.get("m_NowMaxHp"),0,4294967295): return deny("A3A_NOTIFY_ROW")
        for card in next["cards"]:
            if int(card["m_card_inst_id"])!=int(r["m_card_inst_id"]): continue
            # SCHeadInfo.OnNewCardDataNotify ignores the decoded maximum HP.
            card["m_NowHp"]=int(r["m_card_NowHp"])
            card["m_NowDamagedState"]=int(r["m_NowDamagedState"])
            events.append("Event_XueLiang_Changed")
            break
    if events.is_empty(): return deny("A3A_NO_MATCH_NO_LOCAL_COMMIT")
    if not valid_state(next): return deny("A3A_POST_STATE")
    return {"ok":true,"state":next,"event_intents":events,"published":false}
