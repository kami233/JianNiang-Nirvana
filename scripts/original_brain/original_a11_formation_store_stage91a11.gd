extends "res://scripts/original_brain/original_a10b_unified_equipment_store_stage91a10b.gd"
# Extend the existing admission family so inherited commit/replay and single writer remain in force.
const A11_KIND="A11_FORM_REORDER_ACK_V1"
const A11_VISIBLE=[0,2,3,4,5]
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A11_EXPLICIT_TEST")=="1" and super.attach(path)
func _a11_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A11_KIND
func a10b_op(ops: Array) -> bool:
    return _a11_op(ops) or super.a10b_op(ops)
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if _a11_op(ops):
        var h: Dictionary=load_latest()
        if not h.get("ok",false) or int(h.get("generation",0))<42 or not tx_id.begins_with("A10B_FORM_UI_"): return deny("A11_HEAD")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var r: Dictionary=h["transactions"][tx]
        if _a11_op(r["ops"]) and (int(r["generation"])<43 or not str(tx).begins_with("A10B_FORM_UI_")): return deny("A11_REPLAY_SCOPE")
    return h
# Source UploadForm serializes occupied logical positions in ascending order. Known pair only.
func reorder_body(state: Dictionary,form_id: int,src: int,dst: int) -> Dictionary:
    if form_id!=0 or src==dst or src not in A11_VISIBLE or dst not in A11_VISIBLE or not valid_state(state): return {}
    if int(state["packet_context"]["m_MyId"])!=123 or state["forms"].size()!=2 or int(state["forms"][0]["m_form_idx"])!=0 or int(state["forms"][1]["m_form_idx"])!=8: return {}
    var by_pos: Dictionary={}
    for sl in state["forms"][0]["m_slots"]:
        var pos: int=int(sl["m_pos"])
        if pos not in A11_VISIBLE or by_pos.has(pos): return {}
        by_pos[pos]=int(sl["m_card_inst_id"])
    if not by_pos.has(src): return {}
    var iid: int=by_pos[src];var other: int=int(by_pos.get(dst,0))
    by_pos.erase(src);by_pos[dst]=iid
    if other>0: by_pos[src]=other
    var slots: Array=[]
    for pos in range(6):
        if by_pos.has(pos): slots.append({"m_pos":pos,"m_card_inst_id":by_pos[pos]})
    return {"m_form":{"m_form_idx":form_id,"m_slots":slots}}
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not _a11_op(ops): return super._derive(state,ops)
    var op: Dictionary=ops[0]
    if OS.get_environment("JN_O11A11_EXPLICIT_TEST")!="1" or not _shape(op,["kind","source","target","wire"]) or not _integer(op.get("source"),0,5) or not _integer(op.get("target"),0,5): return deny("A11_SCOPE")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_FORM_UI_") or not _integer(w.get("request_code"),1054,1054) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("ack")!=null: return deny("A11_ACK")
    var body: Variant=_decode_typed({"m_form":{"m_form_idx":"UCHAR","m_slots":[{"m_pos":"UCHAR","m_card_inst_id":"UINT"}]}},w.get("body"))
    var expected: Dictionary=reorder_body(state,0,int(op["source"]),int(op["target"]))
    if expected.is_empty() or not body is Dictionary or not _same(body,expected): return deny("A11_REORDER")
    var next: Dictionary=state.duplicate(true);next["forms"][0]=expected["m_form"]
    if not valid_state(next): return deny("A11_POST_STATE")
    return {"ok":true,"state":next,"event_intents":["Event_Form_Changed"],"published":false}
