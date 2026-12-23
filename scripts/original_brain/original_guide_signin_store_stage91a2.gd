extends "res://scripts/original_brain/original_persistent_player_store_stage90cb.gd"
# Extend only a separate, explicit synthetic account. The existing store is untouched.
const A2_KIND="GUIDE_SIGNIN_RESPONSE_V1"
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A2_EXPLICIT_TEST")=="1" and _absolute(path).get_file()=="JN_A11O9D_o9e_cb_a2_account" and super.attach(path)
func _a2(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A2_KIND
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if _a2(ops) and (not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id): return deny("A2_TX_BINDING")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var v: Dictionary=super.load_latest()
    if not v.get("ok",false): return v
    for tx in v["transactions"]:
        var ops: Array=v["transactions"][tx]["ops"]
        if _a2(ops) and ops[0]["wire"].get("tx_id")!=tx: return deny("A2_REPLAY_TX_BINDING")
    return v
func _gain_ops(rows: Variant) -> Dictionary:
    if not rows is Array or rows.size()>128: return deny("A2_GAIN_SHAPE")
    var deltas: Array=[]
    var defs: Dictionary=Shared.new().call("definitions")
    if defs.is_empty(): return deny("A2_ITEM_CONFIG")
    for row in rows:
        if not _shape(row,["m_type","m_item_id","m_item_inst_id","m_level"]) or not _integer(row.get("m_type"),0,255) or not _integer(row.get("m_item_id"),0,4294967295) or not _integer(row.get("m_item_inst_id"),0,4294967295) or not _integer(row.get("m_level"),0,255): return deny("A2_GAIN_ROW")
        # SCMaster.GainItem: 0 card, 1 gear, 2 stack/currency, 3 recipe.
        # Do not invent CreateCardInfo, GBook, gear acquisition or recipe ownership.
        if int(row["m_type"])!=2: return deny("A2_GAIN_OWNER_NOT_CLOSED")
        var id: int=int(row["m_item_id"])
        var qty: int=int(row["m_item_inst_id"])
        if id>=1300000000 or (id>=1000000000 and id<1100000000): return deny("A2_ENERGY_REPUTATION_OWNER_NOT_CLOSED")
        if id>=1100000000:
            var base: int=1200000000 if id>=1200000000 else 1100000000
            var unit: int=id-base
            if qty>0 and unit>2147483647/qty: return deny("A2_GAIN_OVERFLOW")
            deltas.append({"domain":"m_money" if base==1200000000 else "m_gold","delta":unit*qty})
        else:
            var domain: String=Shared.new().call("stack_domain",defs,str(id))
            if domain.is_empty(): return deny("A2_UNKNOWN_ITEM")
            # SCItem.CreateItemInfo converts 0 to 1. SCChip does not.
            if qty==0:
                if domain=="items" or int(defs[str(id)]["c_item_type"])==17: qty=1
                else: return deny("A2_ZERO_CHIP_OUTSIDE_SCOPE")
            if qty>2147483647: return deny("A2_STACK_OVERFLOW")
            deltas.append({"domain":domain,"id":id,"delta":qty})
    return {"ok":true,"deltas":deltas}
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not _a2(ops): return super._derive(state,ops)
    if not valid_state(state) or not _shape(ops[0],["kind","wire"]): return deny("A2_STATE_OR_OP")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["tx_id","request","dest","packet","response","body"]) or not _tx_valid(w.get("tx_id")) or w.get("dest")!=122 or not w.get("packet") is Dictionary: return deny("A2_WIRE")
    var req: int=int(w["request"]) if _integer(w.get("request"),0,65535) else -1
    var code: int=int(w["response"]) if _integer(w.get("response"),0,4294967295) else -1
    var packet: Dictionary=w["packet"]
    var body: Variant=w["body"]
    var next: Dictionary=state.duplicate(true)
    var ctx: Dictionary=next["packet_context"]
    var deltas: Array=[]
    var events: Array=[]
    if req==1380 and code==1 and body==null and _shape(packet,["m_step"]) and _integer(packet.get("m_step"),0,255):
        # Last definition of SCBaseInfo.SetClientGuide writes the step, no event.
        ctx["m_client_guide_step"]=int(packet["m_step"])
    elif req==1383 and code==9002013 and _shape(packet,["m_guide_id"]) and _integer(packet.get("m_guide_id"),0,4) and _shape(body,["m_gain_items"]):
        var g: Dictionary=_gain_ops(body["m_gain_items"])
        if not g.get("ok",false): return g
        deltas=g["deltas"]
    elif req==1350 and code==9002018 and _shape(packet,["m_step"]) and _integer(packet.get("m_step"),0,254) and packet["m_step"]==ctx["m_sign_in_step"] and ctx["m_signed_in"]==false:
        if not _shape(body,["m_gain_item_batch","m_gain_gold","m_gain_money"]) or not _shape(body["m_gain_item_batch"],["m_gain_items"]) or not _shape(body["m_gain_gold"],["m_gold"]) or not _shape(body["m_gain_money"],["m_money"]) or not _integer(body["m_gain_gold"].get("m_gold"),0,2147483647) or not _integer(body["m_gain_money"].get("m_money"),0,2147483647): return deny("A2_SIGNIN_BODY")
        var g: Dictionary=_gain_ops(body["m_gain_item_batch"]["m_gain_items"])
        if not g.get("ok",false): return g
        ctx["m_sign_in_step"]=int(ctx["m_sign_in_step"])+1
        ctx["m_signed_in"]=true
        events=["Event_SignIn_Changed","Event_SignIn_Changed"]
        deltas=g["deltas"]
        deltas.append({"domain":"m_gold","delta":int(body["m_gain_gold"]["m_gold"])})
        deltas.append({"domain":"m_money","delta":int(body["m_gain_money"]["m_money"])})
    else: return deny("A2_REQUEST_RESPONSE_OR_SCOPE")
    if not deltas.is_empty():
        var result: Dictionary=Shared.new().call("prepare_resource_delta",state["resources"],deltas)
        if not result.get("ok",false): return result
        next["resources"]=result["state"]
        events.append_array(result["event_intents"])
    if not valid_state(next): return deny("A2_POST_STATE")
    return {"ok":true,"state":next,"event_intents":events,"published":false}
