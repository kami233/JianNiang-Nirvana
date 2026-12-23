extends RefCounted
# Consistency proposal only: no account binding, write, publication or transport.
# Use the existing Store's pure derive on a cleaned COPY, never on live state.
const STORE_PATH="res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd"
var _pending: Dictionary={}
func denied(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"master_blocked":14}
func same(store: RefCounted,a: Variant,b: Variant) -> bool:
    return bool(store.call("_same",a,b))
func scope(store: RefCounted,head: Dictionary) -> bool:
    return OS.get_environment("JN_O13_STAGE93D6Q1_EXPLICIT_TEST")=="1" and store!=null and store.get_script().resource_path==STORE_PATH and head.get("state") is Dictionary and head.get("real_player_bound",true)==false and int(head.get("master_blocked",0))==14 and store.call("magic93_j_scope",int(head.get("generation",0))) and str(head.get("token","")).length()==64 and store.call("valid_state",head["state"])
func plan(store: RefCounted,head: Dictionary,packet: Dictionary) -> Dictionary:
    if not scope(store,head): return denied("SCOPE")
    var state: Dictionary=head["state"]
    if not store.call("_shape",packet,["m_forms","m_main_card_inst_id","m_make_item"]): return denied("PACKET")
    if not store.call("_integer",packet.get("m_main_card_inst_id"),1,4294967295): return denied("MAIN")
    var mk: Variant=packet.get("m_make_item")
    if not store.call("_shape",mk,["m_card_inst_id","m_equipFabao_SlotIdx","m_fabao_inst_id","m_fabao_to_card_inst_id","m_recipe_id"]): return denied("MAKE")
    var ids: Variant=mk.get("m_card_inst_id")
    if not ids is Array or ids.size()!=2: return denied("MATERIAL_COUNT")
    if not store.call("_integer",ids[0],1,4294967295) or not store.call("_integer",ids[1],int(packet["m_main_card_inst_id"]),int(packet["m_main_card_inst_id"])): return denied("IDS")
    var material: int=int(ids[0]);var main: int=int(ids[1])
    if material==main: return denied("SELF")
    # Expedition and other formation types are not certified by this adapter.
    if not same(store,state["packet_context"]["m_MyExplitionInfo"]["m_info"],[]): return denied("EXPEDITION")
    var cleaned: Dictionary=state.duplicate(true)
    var source_forms: Array=[];var corrected: Array=[];var affected: Array=[]
    for f in cleaned["forms"]:
        var hits: int=0
        for sl in f["m_slots"]:
            if int(sl["m_card_inst_id"])==material: hits+=1
        if hits==0: continue
        # Exact, unambiguous even-form subset only. Original changeEvolveForm
        # has additional slot normalization for position 1; do not guess it.
        if hits!=1 or int(f["m_form_idx"]) not in [0,8]: return denied("FORM_SCOPE")
        var prior: Array=f["m_slots"].duplicate(true)
        var last: int=-1;var kept: Array=[]
        for sl in prior:
            var pos: int=int(sl["m_pos"])
            if pos==1 or pos<=last: return denied("AMBIGUOUS_SOURCE_POSITION")
            last=pos
            if int(sl["m_card_inst_id"])!=material: kept.append(sl.duplicate(true))
        var idx: int=int(f["m_form_idx"])
        if not affected.is_empty() and idx<=int(affected[-1]): return denied("FORM_ORDER")
        affected.append(idx)
        source_forms.append({"m_form_idx":idx,"m_slots":prior})
        corrected.append({"m_form_idx":idx,"m_slots":kept.duplicate(true)})
        f["m_slots"]=kept
    if affected.is_empty(): return denied("NOT_IN_FORM")
    if not same(store,packet["m_forms"],source_forms): return denied("SOURCE_FORM_PACKET")
    var normalized: Dictionary=packet.duplicate(true);normalized["m_forms"]=[]
    if not store.call("valid_state",cleaned) or (store.call("magic93_j_offer",cleaned,normalized) as Dictionary).is_empty(): return denied("EXISTING_OWNER_REJECT")
    return {"ok":true,"source_packet":packet.duplicate(true),"normalized_packet":normalized,"cleaned":cleaned,"corrected_forms":corrected,"affected":affected,"published":false}
func issue(store: RefCounted,head: Dictionary,packet: Dictionary,confirmed: bool) -> Dictionary:
    if not confirmed or not _pending.is_empty(): return denied("CONFIRM_OR_BUSY")
    var p: Dictionary=plan(store,head,packet)
    if not p.get("ok",false): return p
    _pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"generation":head["generation"],"token":head["token"],"state":head["state"].duplicate(true),"packet":packet.duplicate(true)}
    return {"ok":true,"ticket":_pending["ticket"],"request_code":1164,"dest":122,"packet":packet.duplicate(true),"published":false}
func cancel(ticket: String) -> bool:
    if _pending.is_empty() or ticket!=_pending["ticket"]: return false
    _pending.clear();return true
func accept(store: RefCounted,head: Dictionary,ticket: String,code: int,dest: int,response: int,body: Variant) -> Dictionary:
    if _pending.is_empty() or ticket!=_pending["ticket"] or code!=1164 or dest!=122: return denied("CORRELATION")
    if not scope(store,head) or head["generation"]!=_pending["generation"] or head["token"]!=_pending["token"] or not same(store,head["state"],_pending["state"]):
        _pending.clear();return denied("STALE")
    if response==2 and body==null:
        _pending.clear();return denied("REMOTE_NG")
    if response!=1 or body!=null: return denied("CODE_BODY")
    var packet: Dictionary=_pending["packet"].duplicate(true)
    _pending.clear()
    var p: Dictionary=plan(store,head,packet)
    if not p.get("ok",false): return p
    var op: Dictionary={"kind":"STAGE93D6J_EVOLVE_ACK_V1","wire":{"tx_id":"A10B_93D6J_EVOLVE_"+str(int(head["generation"])),"request_code":1164,"response_code":1,"dest":122,"packet":p["normalized_packet"],"result":null}}
    var result: Dictionary=store.call("magic93_i_derive",p["cleaned"],op,true)
    if not result.get("ok",false) or result.get("published",true) or not store.call("valid_state",result.get("state")): return denied("DERIVE")
    if not same(store,result["state"]["forms"],p["cleaned"]["forms"]): return denied("FORM_DRIFT")
    var events: Array=result["event_intents"].duplicate(true)
    for idx in p["affected"]: events.append("Event_Form_Changed")
    # A plan for a later local atomic commit; never execute 1054 here.
    return {"ok":true,"state":result["state"],"source_packet":packet,"normalized_packet":p["normalized_packet"],"corrected_forms":p["corrected_forms"],"affected":p["affected"],"event_intents":events,"published":false,"master_blocked":14}
