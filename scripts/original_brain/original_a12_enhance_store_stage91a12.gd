extends "res://scripts/original_brain/original_a11a_member_store_stage91a11a.gd"
# Explicit private 1058 admission. Reuse existing Stage87B/89E resource replay.
const A12_KIND="A12_ENHANCE_ACK_V1"
const A12_Enhance=preload("res://scripts/original_brain/original_enhance_projection_stage78.gd")
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A12_EXPLICIT_TEST")=="1" and super.attach(path)
func a12_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A12_KIND
func a10b_op(ops: Array) -> bool:
    return a12_op(ops) or super.a10b_op(ops)
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a12_op(ops):
        if not ops[0].get("wire") is Dictionary or ops[0]["wire"].get("tx_id")!=tx_id: return deny("A12_TX")
        var h: Dictionary=load_latest()
        if not h.get("ok",false) or int(h.get("generation",0))<49: return deny("A12_HEAD")
        if not h["transactions"].has(tx_id) and tx_id!="A10B_ENHANCE_"+str(expected_generation): return deny("A12_TX_GENERATION")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var rec: Dictionary=h["transactions"][tx]
        if a12_op(rec["ops"]) and (int(rec["generation"])<50 or str(tx)!="A10B_ENHANCE_"+str(int(rec["generation"])-1) or rec["ops"][0]["wire"].get("tx_id")!=tx): return deny("A12_REPLAY_BINDING")
    return h
func enhancement_offer(state: Dictionary,iid: int) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return {}
    var loc: Dictionary=_a10b_location(state,iid)
    if loc.is_empty(): return {}
    var g: Dictionary=loc["gear"];var fid: int=int(g["m_fabao_id"]);var lv: int=int(g["m_level"])
    var cfg: Dictionary=_a10b_catalog.call("config","Fabaos",fid)
    if cfg.is_empty() or not cfg.get("element_type") in ["jp","fj","gr","yl","hd","dd"]: return {}
    var color: String=str(cfg.get("color",""));var player: int=int(state["packet_context"]["m_level"]);var money: int=int(state["resources"]["m_money"])
    var port: RefCounted=A12_Enhance.new();var cap: int=mini(int(A12_Enhance.CAPS.get(color,0)),mini(int(cfg.get("lvlimit",0)),player*2))
    var gate: String=port.call("gate",color,lv,player,money)
    if lv>=cap and gate=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED": gate="CONFIG_CAP"
    var power: Dictionary=_a10b_catalog.call("base_fabao",fid,lv)
    if not power.get("ok",false): return {}
    return {"iid":iid,"fid":fid,"host":loc["host"],"pos":loc["pos"],"level":lv,"power":power["power"],"cost":port.call("cost",lv),"cap":cap,"money":money,"gate":gate,"allowed":gate=="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" and lv<cap}
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a12_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A12_EXPLICIT_TEST")!="1" or not _shape(ops[0],["kind","wire","preview_cost"]): return deny("A12_SCOPE")
    var w: Variant=ops[0].get("wire")
    if not _shape(w,["seq","tx_id","request_code","response_code","dest","packet","result"]) or not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_ENHANCE_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1058,1058) or not _integer(w.get("response_code"),9002005,9002005) or not _integer(w.get("dest"),122,122): return deny("A12_ACK")
    var body: Variant=_decode_typed({"m_from_card":"BOOL","m_card_inst_id":"UINT","m_fabao_inst_id":"UINT","m_IsAuto":"BOOL"},w.get("packet"))
    var ack: Variant=_decode_typed({"m_cost_money":"UINT","m_level_add":["UCHAR"]},w.get("result"))
    if not body is Dictionary or not ack is Dictionary: return deny("A12_SCHEMA")
    var offer: Dictionary=enhancement_offer(state,int(body["m_fabao_inst_id"]))
    if not offer.get("allowed",false) or int(body["m_card_inst_id"])!=int(offer["host"]) or body["m_from_card"]!=(int(offer["host"])>0) or not _integer(ops[0].get("preview_cost"),int(offer["cost"]),int(offer["cost"])): return deny("A12_OFFER")
    var deltas: Array=ack["m_level_add"]
    # Positive-success subset; no conjecture about server RNG, cost formula or zero delta behavior.
    if deltas.is_empty() or deltas.size()>255 or (not body["m_IsAuto"] and deltas.size()!=1) or int(ack["m_cost_money"])<=0 or int(ack["m_cost_money"])>int(offer["money"]): return deny("A12_RESPONSE_RANGE")
    var level: int=int(offer["level"])
    for delta in deltas:
        if int(delta)<=0: return deny("A12_ZERO_DELTA")
        level+=int(delta)
    if level>int(offer["cap"]): return deny("A12_FINAL_CAP")
    var next: Dictionary=state.duplicate(true);var loc: Dictionary=_a10b_location(next,int(body["m_fabao_inst_id"]))
    loc["gear"]["m_level"]=level;next["resources"]["m_money"]=int(offer["money"])-int(ack["m_cost_money"])
    if not valid_state(next): return deny("A12_POST_STATE")
    # Independently compare with already-certified historical replay; no new resource formula.
    var legacy: Dictionary=super._derive(state,[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false) or not _same(legacy.get("state",{}),next): return deny("A12_LEGACY_PARITY:"+str(legacy.get("reason","STATE")))
    var events: Array=["Event_Money_Changed"]
    for delta in deltas: events.append("Event_Card_Changed" if body["m_from_card"] else "Event_FabaoList_Changed")
    return {"ok":true,"state":next,"event_intents":events,"published":false}
