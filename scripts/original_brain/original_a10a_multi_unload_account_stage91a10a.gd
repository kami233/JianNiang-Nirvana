extends "res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd"
const FormationStore=preload("res://scripts/original_brain/original_a10a_multi_unload_store_stage91a10a.gd")
const FormationAttr=preload("res://scripts/original_brain/original_a7_formation_attributes_stage91a7.gd")
func _enabled() -> bool:
    return OS.get_environment("JN_O11A10A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A10_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A9A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A9_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A8_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A7_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A4_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3C_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A2_EXPLICIT_TEST")=="1" and super._enabled()
func _bind(path: String,player_id: int,_initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return false
    var s: RefCounted=FormationStore.new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or int(h.get("generation",0)) not in [26,27] or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release");return false
    var b: RefCounted=_project(s,h["state"])
    if b==null:
        s.call("release");return false
    _store=s;_master=b;_head=h.duplicate(true);_fault=false
    return true
func submit_test(tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    if not _enabled() or _store==null or not _store.call("a10a_op",ops): return {"ok":false,"reason":"A10A_SCOPE"}
    return super.submit_test(tx,ops,generation,token)
func attributes(iid: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A7_NO_OWNER"}
    return FormationAttr.from_master(_master,v["state"],iid)
