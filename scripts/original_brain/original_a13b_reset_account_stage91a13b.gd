extends "res://scripts/original_brain/original_a10b_unified_equipment_account_stage91a10b.gd"
const A13BStore=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
func _enabled() -> bool:
    return OS.get_environment("JN_O11A13B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A13A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A13_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A12_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A11A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A11_EXPLICIT_TEST")=="1" and super._enabled()
func _bind(path: String,player_id: int,_initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return false
    var s: RefCounted=A13BStore.new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or int(h.get("generation",0))<63 or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release");return false
    var b: RefCounted=_project(s,h["state"])
    if b==null:
        s.call("release");return false
    _store=s;_master=b;_head=h.duplicate(true);_fault=false
    return true
func reset_offer(iid: int,locks: Array,confirmed: bool,generation: int,token: String) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    return _store.call("reset_offer",v["state"],iid,locks,confirmed).duplicate(true)
func submit_test(tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    if not _enabled() or _store==null or not _store.call("a13b_op",ops): return {"ok":false,"reason":"A13B_SCOPE"}
    return super.submit_test(tx,ops,generation,token)
func runtime_gear(iid: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {}
    var rt: RefCounted=_master.get("_runtime") as RefCounted
    if rt==null: return {}
    var index: RefCounted=rt.get("_live_index") as RefCounted
    var loc: Dictionary=index.call("owner_of_fabao",iid)
    var fb: Dictionary={}
    if loc.get("where")=="BAG": fb=index.call("fabao_by_inst_id",iid).duplicate(true)
    elif loc.get("where")=="EQUIPPED":
        var card: Dictionary=index.call("card_by_inst_id",int(loc["card"]))
        for sl in card.get("m_slots",[]):
            if int(sl["m_slot_idx"])==int(loc["slot"]) and int(sl["m_fabao"]["m_fabao_inst_id"])==iid: fb=sl["m_fabao"].duplicate(true)
    if fb.is_empty(): return {}
    return {"iid":iid,"fid":fb["m_fabao_id"],"level":fb["m_level"],"power":fb["power"],"location":loc,"enchant_level":fb["m_enchant_level"],"enchant_exp":fb["m_enchant_exp"],"props":[fb["m_enchant_prop_id1"],fb["m_enchant_prop_id2"],fb["m_enchant_prop_id3"]]}
