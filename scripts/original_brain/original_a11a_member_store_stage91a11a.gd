extends "res://scripts/original_brain/original_a11_formation_store_stage91a11.gd"
# Known pair only, explicit private account. No global formation inference.
const A11A_KIND="A11A_FORM_MEMBER_ACK_V1"
func attach(path: String) -> bool:
    return OS.get_environment("JN_O11A11A_EXPLICIT_TEST")=="1" and super.attach(path)
func _a11a_op(ops: Array) -> bool:
    return ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A11A_KIND
func a10b_op(ops: Array) -> bool:
    return _a11a_op(ops) or super.a10b_op(ops)
func commit(tx_id: String,ops: Array,expected_generation: int,expected_token: String) -> Dictionary:
    if _a11a_op(ops):
        var h: Dictionary=load_latest()
        if not h.get("ok",false) or int(h.get("generation",0))<45 or not tx_id.begins_with("A10B_MEMBER_"): return deny("A11A_HEAD")
    return super.commit(tx_id,ops,expected_generation,expected_token)
func load_latest() -> Dictionary:
    var h: Dictionary=super.load_latest()
    if not h.get("ok",false): return h
    for tx in h["transactions"]:
        var r: Dictionary=h["transactions"][tx]
        if _a11a_op(r["ops"]) and (int(r["generation"])<46 or not str(tx).begins_with("A10B_MEMBER_")): return deny("A11A_REPLAY_SCOPE")
    return h
func main_limit(level: int) -> int:
    if level<1: return 0
    if level<9: return 3
    if level<15: return 4
    return 5
func family(cid: int) -> int:
    return cid-(cid%1000-cid%10)
func _pair_ok(state: Dictionary) -> bool:
    if not valid_state(state) or int(state["packet_context"]["m_MyId"])!=123 or state["forms"].size()!=2 or int(state["forms"][0]["m_form_idx"])!=0 or int(state["forms"][1]["m_form_idx"])!=8: return false
    # Explicit empty expedition snapshot required; unknown/active expedition stays blocked.
    if not _same(state["packet_context"].get("m_MyExplitionInfo"),{"m_info":[]}): return false
    for sl in state["forms"][0]["m_slots"]:
        if int(sl["m_pos"]) not in A11_VISIBLE: return false
    return true
func selected_ids(state: Dictionary) -> Array:
    var result: Array=[]
    if not _pair_ok(state): return result
    for sl in state["forms"][0]["m_slots"]: result.append(int(sl["m_card_inst_id"]))
    return result
func candidate_rows(state: Dictionary,form_id: int) -> Dictionary:
    if form_id!=0 or not _pair_ok(state): return {}
    var selected: Array=selected_ids(state);var support_families: Array=[];var main_families: Array=[];var rows: Array=[]
    for sl in state["forms"][1]["m_slots"]:
        var c: Dictionary=_a10_card(state,int(sl["m_card_inst_id"]))
        if c.is_empty(): return {}
        support_families.append(family(int(c["m_card_id"])))
    for iid in selected:
        var c: Dictionary=_a10_card(state,iid)
        if c.is_empty(): return {}
        main_families.append(family(int(c["m_card_id"])))
    var limit: int=main_limit(int(state["packet_context"]["m_level"]))
    for c in state["cards"]:
        var iid: int=int(c["m_card_inst_id"]);var cid: int=int(c["m_card_id"]);var fam: int=family(cid);var checked: bool=iid in selected;var reason: String="OK"
        # Source order: other-form family check BEFORE selected check.
        if fam in support_families: reason="OTHER_FORM_FAMILY"
        elif not checked and fam in main_families: reason="SAME_FORM_FAMILY"
        elif not checked and selected.size()>=limit: reason="LEVEL_LIMIT"
        rows.append({"iid":iid,"card_id":cid,"selected":checked,"enabled":reason=="OK","reason":reason})
    return {"form_id":0,"selected":selected,"limit":limit,"rows":rows,"support_readonly":true,"expedition_empty":true}
func member_body(state: Dictionary,form_id: int,selected: Array) -> Dictionary:
    var cand: Dictionary=candidate_rows(state,form_id)
    if cand.is_empty() or selected.is_empty() or selected.size()>int(cand["limit"]): return {}
    var current: Array=cand["selected"];var wanted: Array=[]
    for iid in selected:
        if not _integer(iid,1,4294967295) or int(iid) in wanted: return {}
        wanted.append(int(iid))
    var removed: Array=[];var added: Array=[]
    for iid in current:
        if iid not in wanted: removed.append(iid)
    for iid in wanted:
        if iid not in current: added.append(iid)
    # Local subset: one toggle per commit, no empty main. Retain blocked incumbents.
    if removed.size()+added.size()!=1: return {}
    var toggled: int=int(removed[0] if not removed.is_empty() else added[0]);var enabled: bool=false
    for row in cand["rows"]:
        if int(row["iid"])==toggled: enabled=bool(row["enabled"])
    if not enabled: return {}
    var ordered: Array=current.duplicate()
    if not removed.is_empty(): ordered.erase(toggled)
    else: ordered.append(toggled)
    if not _same(ordered,wanted): return {}
    # FillCards removes absent IDs, keeps positions, inserts new IDs in first free logical slot.
    var by_pos: Dictionary={}
    for sl in state["forms"][0]["m_slots"]:
        if int(sl["m_card_inst_id"]) in wanted: by_pos[int(sl["m_pos"])]=int(sl["m_card_inst_id"])
    for iid in added:
        for pos in range(6):
            if not by_pos.has(pos):
                # Original UploadForm hidden-slot repair is not yet certified. Fail closed.
                if pos not in A11_VISIBLE or pos==3: return {}
                by_pos[pos]=iid;break
    if by_pos.has(3): return {} # GUIDE_SETFORM step-7 may rewrite position 3; not admitted yet.
    var slots: Array=[]
    for pos in range(6):
        if by_pos.has(pos): slots.append({"m_pos":pos,"m_card_inst_id":by_pos[pos]})
    return {"m_form":{"m_form_idx":0,"m_slots":slots}}
func _derive(state: Dictionary,ops: Array) -> Dictionary:
    if not _a11a_op(ops): return super._derive(state,ops)
    var op: Dictionary=ops[0]
    if OS.get_environment("JN_O11A11A_EXPLICIT_TEST")!="1" or not _shape(op,["kind","selected","wire"]) or not op.get("selected") is Array: return deny("A11A_SCOPE")
    var w: Variant=op.get("wire")
    if not _shape(w,["tx_id","request_code","response_code","dest","body","ack"]) or not _tx_valid(w.get("tx_id")) or not str(w["tx_id"]).begins_with("A10B_MEMBER_") or not _integer(w.get("request_code"),1054,1054) or not _integer(w.get("response_code"),1,1) or not _integer(w.get("dest"),122,122) or w.get("ack")!=null: return deny("A11A_ACK")
    var expected: Dictionary=member_body(state,0,op["selected"])
    var body: Variant=_decode_typed({"m_form":{"m_form_idx":"UCHAR","m_slots":[{"m_pos":"UCHAR","m_card_inst_id":"UINT"}]}},w.get("body"))
    if expected.is_empty() or not body is Dictionary or not _same(expected,body): return deny("A11A_MEMBER_BODY")
    var next: Dictionary=state.duplicate(true);next["forms"][0]=expected["m_form"]
    if not valid_state(next): return deny("A11A_POST_STATE")
    return {"ok":true,"state":next,"event_intents":["Event_Form_Changed"],"published":false}
