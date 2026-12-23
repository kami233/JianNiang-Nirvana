extends "res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd"
const FormationStore=preload("res://scripts/original_brain/original_a7_formation_snapshot_store_stage91a7.gd")
const FormationAttr=preload("res://scripts/original_brain/original_a7_formation_attributes_stage91a7.gd")
func _enabled() -> bool:
    return OS.get_environment("JN_O11A7_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A4_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3C_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A2_EXPLICIT_TEST")=="1" and super._enabled()
func _bind(path: String,player_id: int,_initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return false
    var s: RefCounted=FormationStore.new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or int(h.get("generation",0)) not in [12,13] or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release");return false
    var b: RefCounted=_project(s,h["state"])
    if b==null:
        s.call("release");return false
    _store=s;_master=b;_head=h.duplicate(true);_fault=false
    return true
func submit_test(tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    if not _enabled() or _store==null or not _store.call("a7_op",ops): return {"ok":false,"reason":"A7_SCOPE"}
    return super.submit_test(tx,ops,generation,token)
func attributes(iid: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A7_NO_OWNER"}
    return FormationAttr.from_master(_master,v["state"],iid)
func candidate_attributes(ops: Array) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty() or not _store.call("a7_op",ops): return {}
    var preview: Dictionary=_store.call("_derive",v["state"],ops)
    if not preview.get("ok",false): return preview
    var candidate: RefCounted=_project(_store,preview["state"])
    if candidate==null: return {"ok":false,"reason":"A7_CANDIDATE_MASTER"}
    var out: Dictionary={}
    for iid in [901,902,904]: out[str(iid)]=FormationAttr.from_master(candidate,preview["state"],iid)
    var closed: bool=candidate.call("close_assembly")
    return {"ok":closed,"rows":out}
