extends "res://scripts/original_brain/original_a12_enhance_store_stage91a12.gd"
# Private test stock is explicitly NOT a game reward. 1450 only; 1451 remains closed.
const A13_KIND="A13_DEVELOP_ACK_V1"
const A13_STOCK="A13_TEST_STOCK_V1"
const A13Preview=preload("res://scripts/original_brain/original_formal_develop_preview_stage77.gd")
const A13_XP={7011:10,7012:100,7013:500,7014:10000}
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A13_EXPLICIT_TEST")=="1" and super.attach(path)
func a13_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind") in [A13_KIND,A13_STOCK]
func a10b_op(ops: Array) -> bool:
    return a13_op(ops) or super.a10b_op(ops)
func a13_binding(tx: String,op: Dictionary,generation: int) -> bool:
    if not op.get("wire") is Dictionary or op["wire"].get("tx_id")!=tx: return false
    if op["kind"]==A13_STOCK: return generation==58 and tx=="A10B_A13_STOCK_57"
    return generation>=59 and tx=="A10B_A13_DEVELOP_"+str(generation-1)
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if a13_op(ops):
        var h: Dictionary=load_latest()
        if not h.get("ok",false): return h
        var gen: int=int(h["transactions"][tx_id]["generation"]) if h["transactions"].has(tx_id) else expected_generation+1
        if not a13_binding(tx_id,ops[0],gen): return deny("A13_TX_GENERATION")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var r: Dictionary=h["transactions"][tx]
        if a13_op(r["ops"]) and not a13_binding(tx,r["ops"][0],int(r["generation"])): return deny("A13_REPLAY_BINDING")
    return h
func reset_gate(state: Dictionary,iid: int) -> String:
    if not valid_state(state) or _a10b_location(state,iid).is_empty(): return "UNKNOWN"
    if int(state["packet_context"]["m_level"])<23: return "PLAYER_LEVEL_23"
    return "RESET_NOT_ADMITTED"
func develop_offer(state: Dictionary,iid: int,materials: Array) -> Dictionary:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return {}
    var loc: Dictionary=_a10b_location(state,iid)
    if loc.is_empty(): return {}
    var g: Dictionary=loc["gear"];var cfg: Dictionary=_a10b_catalog.call("config","Fabaos",int(g["m_fabao_id"]))
    if not cfg.get("element_type") in ["jp","fj","gr","yl","hd","dd"]: return {}
    var level: int=int(g["m_enchant_level"]);var exp: int=int(g["m_enchant_exp"])
    if level<0 or level>=6 or exp<0 or materials.size()!=4: return {}
    var seen: Dictionary={};var cost: int=0
    for i in range(4):
        var row: Variant=materials[i]
        if not _shape(row,["m_item_id","m_quantity"]) or not _integer(row.get("m_item_id"),7011+i,7011+i) or not _integer(row.get("m_quantity"),0,4294967295): return {}
        var item: int=int(row["m_item_id"]);var qty: int=int(row["m_quantity"])
        if qty>int(state["resources"]["items"].get(str(item),0)): return {}
        seen[item]=qty;cost+=qty*int(A13_XP[item])
    if cost<=0 or cost>int(state["resources"]["m_money"]): return {}
    var pr: RefCounted=A13Preview.new()
    if not pr.call("load_source"): return {}
    if exp>=int(pr.call("required_exp",level)): return {}
    var result: Dictionary=pr.call("preview_exp",level,exp,cost)
    if result.is_empty() or int(result["level"])>6: return {}
    return {"iid":iid,"host":loc["host"],"old":level,"old_exp":exp,"cost":cost,"level":result["level"],"exp":result["exp"],"materials":materials.duplicate(true)}
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not a13_op(ops): return super._derive(state,ops)
    if OS.get_environment("JN_O11A13_EXPLICIT_TEST")!="1" or not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123: return deny("A13_SCOPE")
    var op: Dictionary=ops[0];var w: Variant=op.get("wire")
    if op["kind"]==A13_STOCK:
        if not _shape(op,["kind","wire","materials"]) or not _shape(w,["tx_id"]) or w["tx_id"]!="A10B_A13_STOCK_57" or not _same(op["materials"],{"7011":5,"7012":1}) or not _same(state["resources"]["items"],{"8001":14}) or int(state["resources"]["m_money"])!=10264: return deny("A13_STOCK_SCOPE")
        var seeded: Dictionary=state.duplicate(true)
        seeded["resources"]["items"]["7011"]=5;seeded["resources"]["items"]["7012"]=1
        if not valid_state(seeded): return deny("A13_STOCK_STATE")
        return {"ok":true,"state":seeded,"event_intents":["TEST_ONLY_MATERIAL_STOCK"],"published":false}
    if not _shape(op,["kind","wire"]) or not _shape(w,["seq","tx_id","request_code","response_code","dest","packet","result","context"]) or not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_A13_DEVELOP_") or not _integer(w.get("seq"),1,1) or not _integer(w.get("request_code"),1450,1450) or not _integer(w.get("response_code"),9003530,9003530) or not _integer(w.get("dest"),122,122): return deny("A13_ACK")
    var body: Variant=_decode_typed({"m_from_card":"BOOL","m_card_inst_id":"UINT","m_fabao_inst_id":"UINT","m_materials":[{"m_item_id":"UINT","m_quantity":"UINT"}]},w.get("packet"))
    var ack: Variant=_decode_typed({"m_final_exp":"UINT","m_final_level":"UCHAR"},w.get("result"))
    var ctx: Variant=_decode_typed({"m_cost":"UINT","m_old_enchant_level":"UCHAR"},w.get("context"))
    if not body is Dictionary or not ack is Dictionary or not ctx is Dictionary: return deny("A13_SCHEMA")
    var q: Dictionary=develop_offer(state,int(body["m_fabao_inst_id"]),body["m_materials"])
    if q.is_empty() or int(body["m_card_inst_id"])!=int(q["host"]) or body["m_from_card"]!=(int(q["host"])>0) or int(ctx["m_cost"])!=int(q["cost"]) or int(ctx["m_old_enchant_level"])!=int(q["old"]) or int(ack["m_final_level"])!=int(q["level"]) or int(ack["m_final_exp"])!=int(q["exp"]): return deny("A13_OFFER_OR_RESULT")
    var next: Dictionary=state.duplicate(true);var g: Dictionary=_a10b_location(next,int(body["m_fabao_inst_id"]))["gear"]
    var events: Array=[]
    for row in body["m_materials"]:
        var qty: int=int(row["m_quantity"])
        if qty==0: continue
        var key: String=str(int(row["m_item_id"]));var left: int=int(next["resources"]["items"][key])-qty
        if left==0: next["resources"]["items"].erase(key)
        else: next["resources"]["items"][key]=left
        events.append("Event_ItemList_Changed")
    next["resources"]["m_money"]=int(next["resources"]["m_money"])-int(q["cost"]);events.append("Event_Money_Changed")
    g["m_enchant_level"]=ack["m_final_level"];g["m_enchant_exp"]=ack["m_final_exp"]
    events.append("Event_Card_Changed" if body["m_from_card"] else "Event_FabaoList_Changed")
    if not valid_state(next): return deny("A13_POST_STATE")
    # The older CB adapter admits 1058 only. Use its detached legacy core (no attach/commit).
    var legacy: Dictionary=LegacyEquipmentOwner.new().call("_derive",_equipment_core(state),[{"kind":"EQUIPMENT_RESPONSE_V1","wire":w.duplicate(true)}])
    if not legacy.get("ok",false) or not _same(legacy.get("state",{}),_equipment_core(next)): return deny("A13_LEGACY_PARITY:"+str(legacy.get("reason","STATE")))
    return {"ok":true,"state":next,"event_intents":events,"published":false}
