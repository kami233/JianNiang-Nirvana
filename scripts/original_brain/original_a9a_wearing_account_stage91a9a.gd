extends "res://scripts/original_brain/original_persistent_master_handoff_stage90cb.gd"
const FormationStore=preload("res://scripts/original_brain/original_a9a_wearing_store_stage91a9a.gd")
const FormationAttr=preload("res://scripts/original_brain/original_a7_formation_attributes_stage91a7.gd")
func _enabled() -> bool:
    return OS.get_environment("JN_O11A9A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A9_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A8_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A7_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A4_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3C_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A3_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A2_EXPLICIT_TEST")=="1" and super._enabled()
func _bind(path: String,player_id: int,_initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return false
    var s: RefCounted=FormationStore.new()
    if not s.call("attach",path) or not s.call("acquire"): return false
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false) or int(h.get("generation",0)) not in [17,18] or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release");return false
    var b: RefCounted=_project(s,h["state"])
    if b==null:
        s.call("release");return false
    _store=s;_master=b;_head=h.duplicate(true);_fault=false
    return true
func open_ui_test(path: String,fixture: Dictionary) -> bool:
    var root_path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    return fixture.is_empty() and not root_path.is_empty() and path==root_path.path_join("JN_A11O9D_o9e_cb_a2_account") and open_test_account(path,123)
func submit_test(_tx: String,_ops: Array,_generation: int,_token: String) -> Dictionary:
    return {"ok":false,"reason":"A9A_DIRECT_WRITE_BLOCKED"}
func confirm_equip(body: Dictionary,generation: int,token: String) -> Dictionary:
    if generation!=17 or not _enabled(): return {"ok":false,"reason":"A9A_CONFIRM_SCOPE"}
    var v: Dictionary=account_view()
    if v.is_empty() or v["generation"]!=generation or v["token"]!=token: return {"ok":false,"reason":"A9A_STALE_CONFIRM"}
    var ops: Array=[{"kind":FormationStore.A9A_KIND,"wire":{"tx_id":FormationStore.A9A_TX,"request_code":1056,"response_code":1,"dest":122,"body":body.duplicate(true),"ack":null}}]
    return super.submit_test(FormationStore.A9A_TX,ops,generation,token)
func attributes(iid: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A7_NO_OWNER"}
    return FormationAttr.from_master(_master,v["state"],iid)
